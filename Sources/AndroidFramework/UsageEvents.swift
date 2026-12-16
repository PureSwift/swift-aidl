import Binder

/// `android.app.usage.UsageEvents`: a run of app usage events, as
/// `UsageStatsManager.queryEvents` returns them.
///
/// Matches `UsageEvents.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Layout |
/// |---|---|
/// | 11–14 | a blob holding a separate parcel: the event count and read index; then, when there are events, a string pool, the events' length in bytes, their start, and the events, whose package and class names are indices into the pool |
/// | 15–16 | the event count and read index, then a `ParcelableUsageEventList`: its class name, the count, and `1` and each event, with names written in place, for as many as fit before the parcel reaches 64 KB; when some did not fit, `0` and a retriever binder |
///
/// Android 15 and 16 choose between the two with the `use_parceled_list`
/// feature flag, which their release configurations turn on and make read-only,
/// so this writes and reads the list there.
///
/// On Android 15 and 16, events that did not fit are left with the sender's
/// retriever: ``events`` holds those read in place, and ``allEvents()`` asks
/// for the rest. Events to send are written inline up to 64 KB, with a
/// retriever hosted in this process for the rest.
///
/// The blob is always written in place; Java moves one over 16 KB to shared
/// memory, and reads either.
public struct UsageEvents: BinderParcelable, Sendable {

    /// The events read or to send. On Android 15 and 16, only those that fit
    /// in the parcel when ``isComplete`` is `false`.
    public private(set) var events: [Event]

    /// The number of events, including any still with the sender.
    public private(set) var count: Int

    /// The index of the next event to read, as `getNextEvent` advances it.
    public var nextIndex: Int32

    /// The sender's retriever for the events that did not fit.
    private var retriever: (any IBinder)?

    public init(_ events: [Event] = [], nextIndex: Int32 = 0) {
        self.events = events
        self.count = events.count
        self.nextIndex = nextIndex
    }

    /// Whether every event is in ``events``, so none has to be asked of the
    /// sender.
    public var isComplete: Bool {
        retriever == nil
    }

    /// Every event, asking the sender's retriever for those that did not fit
    /// in the parcel.
    public func allEvents() async throws -> [Event] {
        guard let retriever else { return events }
        var events = events
        while events.count < count {
            var request = Parcel()
            request.append(Int32(events.count))
            let reply = try await retriever.transact(code: Self.retrieveTransaction, data: request, flags: [])
            var reader = reply.reader()
            try reader.readException()
            let before = events.count
            try Self.readListEvents(into: &events, count: count, from: &reader)
            guard events.count > before else {
                throw UsageEventsError.incomplete(received: events.count, expected: count)
            }
        }
        return events
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init()
        if AndroidRelease.current >= .android15 {
            try readList(from: &reader)
        } else {
            var blob = Parcel(bytes: try reader.readBlob()).reader()
            try readBlob(from: &blob)
        }
    }

    /// A received list whose events are not all here cannot be written again:
    /// send ``allEvents()`` in a new one.
    public func write(to parcel: inout Parcel) throws {
        guard isComplete else { throw UsageEventsError.notWritable }
        if AndroidRelease.current >= .android15 {
            try writeList(to: &parcel)
        } else {
            var blob = Parcel()
            try writeBlob(to: &blob)
            parcel.append(Int32(blob.bytes.count))
            parcel.append(Self.inPlaceBlob)
            parcel.appendRaw(blob.bytes)
        }
    }

    /// `ParcelableUsageEventList`'s Java class.
    static let listClassName = "android.app.usage.ParcelableUsageEventList"

    /// `BlobType::IN_PLACE`.
    static let inPlaceBlob: Int32 = 0

    /// `IBinder.getSuggestedMaxIpcSizeBytes()`: events stop being written
    /// once the parcel reaches this size.
    static let maximumInlineSize = 64 * 1024

    /// `FIRST_CALL_TRANSACTION`, the retriever's only transaction.
    static let retrieveTransaction: UInt32 = 1
}

extension UsageEvents: Equatable {

    /// Equal when they hold the same events and, if any are still with a
    /// sender, the same retriever.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.events == rhs.events && lhs.count == rhs.count && lhs.nextIndex == rhs.nextIndex
            && lhs.retriever === rhs.retriever
    }
}

// MARK: - Event

public extension UsageEvents {

    /// `UsageEvents.Event`: one thing an app or the system did.
    ///
    /// Only the fields for its ``eventType`` are sent: the configuration for
    /// ``configurationChange``, the shortcut for ``shortcutInvocation``, and so
    /// on. Others are dropped.
    struct Event: Equatable, Sendable {

        /// `CONFIGURATION_CHANGE`: sends ``configuration``, which must be set.
        public static let configurationChange: Int32 = 5

        /// `USER_INTERACTION`: sends ``extras`` from Android 15.
        public static let userInteraction: Int32 = 7

        /// `SHORTCUT_INVOCATION`: sends ``shortcutId``.
        public static let shortcutInvocation: Int32 = 8

        /// `CHOOSER_ACTION`: sends ``action``, ``contentType`` and
        /// ``contentAnnotations``.
        public static let chooserAction: Int32 = 9

        /// `STANDBY_BUCKET_CHANGED`: sends ``bucketAndReason``.
        public static let standbyBucketChanged: Int32 = 11

        /// `NOTIFICATION_INTERRUPTION`: sends ``notificationChannelId``.
        public static let notificationInterruption: Int32 = 12

        /// `LOCUS_ID_SET`: sends ``locusId``.
        public static let locusIdSet: Int32 = 30

        public var packageName: String?
        public var className: String?
        public var instanceId: Int32 = 0
        public var taskRootPackageName: String?
        public var taskRootClassName: String?

        /// `Event.*`, such as `1` for `MOVE_TO_FOREGROUND`.
        public var eventType: Int32

        /// Wall-clock milliseconds.
        public var timeStamp: Int64
        public var configuration: Configuration?
        public var shortcutId: String?
        public var action: String?
        public var contentType: String?
        public var contentAnnotations: [String?]?

        /// The standby bucket in the high 16 bits and the reason in the low.
        public var bucketAndReason: Int32 = 0
        public var notificationChannelId: String?
        public var locusId: String?
        public var extras: PersistableBundle?

        /// `FLAG_*` bits.
        public var flags: Int32 = 0

        public init(eventType: Int32, timeStamp: Int64, packageName: String? = nil, className: String? = nil) {
            self.eventType = eventType
            self.timeStamp = timeStamp
            self.packageName = packageName
            self.className = className
        }
    }
}

/// Why ``UsageEvents`` could not be read or written.
public enum UsageEventsError: Error, Equatable, Sendable {

    /// A configuration change event has no configuration.
    case missingConfiguration

    /// The events were sent as this Java class rather than
    /// `ParcelableUsageEventList`.
    case unexpectedClass(String)

    /// A string index is outside the string pool.
    case invalidStringIndex(Int32)

    /// Events were left for a retriever, but the parcel has no binder.
    case missingRetriever

    /// The retriever stopped sending events before the count was reached.
    case incomplete(received: Int, expected: Int)

    /// The events were received and not all are here.
    case notWritable
}

// MARK: - Android 15 and 16

private extension UsageEvents {

    mutating func readList(from reader: inout Parcel.Reader) throws {
        _ = try reader.readInt32()  // the event count, which the list repeats
        nextIndex = try reader.readInt32()
        guard let name = try reader.readString() else { return }
        guard name == Self.listClassName else { throw UsageEventsError.unexpectedClass(name) }
        let count = Int(max(try reader.readInt32(), 0))
        try Self.readListEvents(into: &events, count: count, from: &reader)
        self.count = count
        if events.count < count {
            guard let retriever = try reader.readStrongBinder() else { throw UsageEventsError.missingRetriever }
            self.retriever = retriever
        }
    }

    func writeList(to parcel: inout Parcel) throws {
        parcel.append(Int32(events.count))
        parcel.append(nextIndex)
        parcel.append(Self.listClassName)
        parcel.append(Int32(events.count))
        let next = try Self.writeListEvents(events, from: 0, to: &parcel)
        if next < events.count {
            parcel.append(Int32(0))
            parcel.appendStrongBinder(Retriever(events))
        }
    }

    /// Read `1`-prefixed events until a `0` or the count.
    static func readListEvents(into events: inout [Event], count: Int, from reader: inout Parcel.Reader) throws {
        while events.count < count, try reader.readInt32() != 0 {
            var event = Event(eventType: 0, timeStamp: 0)
            event.packageName = try reader.readString()
            event.className = try reader.readString()
            event.instanceId = try reader.readInt32()
            event.taskRootPackageName = try reader.readString()
            event.taskRootClassName = try reader.readString()
            try event.readTail(from: &reader)
            events.append(event)
        }
    }

    /// Write `1`-prefixed events from `start` while the parcel is under the
    /// inline limit. Returns the next index.
    static func writeListEvents(_ events: [Event], from start: Int, to parcel: inout Parcel) throws -> Int {
        var index = start
        while index < events.count, parcel.bytes.count < maximumInlineSize {
            let event = events[index]
            parcel.append(Int32(1))
            parcel.appendOptionalString(event.packageName)
            parcel.appendOptionalString(event.className)
            parcel.append(event.instanceId)
            parcel.appendOptionalString(event.taskRootPackageName)
            parcel.appendOptionalString(event.taskRootClassName)
            try event.writeTail(to: &parcel)
            index += 1
        }
        return index
    }

    /// The binder `ParcelableUsageEventList` hosts for events that did not fit.
    final class Retriever: BinderStub, @unchecked Sendable {

        let events: [Event]

        init(_ events: [Event]) {
            self.events = events
            super.init(descriptor: "")
        }

        override func onTransact(
            code: UInt32, data: inout Parcel.Reader, reply: inout Parcel, flags: TransactionFlags
        ) async throws -> Bool {
            guard code == UsageEvents.retrieveTransaction else {
                return try await super.onTransact(code: code, data: &data, reply: &reply, flags: flags)
            }
            let start = try data.readInt32()
            guard start >= 0, Int(start) <= events.count else { throw ParcelError.invalidLength(start) }
            reply.writeNoException()
            let next = try UsageEvents.writeListEvents(events, from: Int(start), to: &reply)
            if next < events.count { reply.append(Int32(0)) }
            return true
        }
    }
}

// MARK: - Android 11 to 14

private extension UsageEvents {

    mutating func readBlob(from reader: inout Parcel.Reader) throws {
        let count = try reader.readInt32()
        nextIndex = try reader.readInt32()
        guard count > 0 else { return }
        let pool = try reader.readStringArray() ?? []
        let length = try reader.readInt32()
        _ = try reader.readInt32()  // where reading resumes, which `nextIndex` also says
        guard length >= 0 else { throw ParcelError.invalidLength(length) }
        var list = Parcel(bytes: Array(try reader.read(count: Int(length)))).reader()
        func string(_ index: Int32) throws -> String? {
            guard index >= 0 else { return nil }
            guard index < pool.count else { throw UsageEventsError.invalidStringIndex(index) }
            return pool[Int(index)]
        }
        for _ in 0 ..< count {
            var event = Event(eventType: 0, timeStamp: 0)
            event.packageName = try string(try list.readInt32())
            event.className = try string(try list.readInt32())
            event.instanceId = try list.readInt32()
            event.taskRootPackageName = try string(try list.readInt32())
            event.taskRootClassName = try string(try list.readInt32())
            try event.readTail(from: &list)
            events.append(event)
        }
        self.count = events.count
    }

    /// The string pool is sorted as Java's `String.compareTo` sorts, by UTF-16
    /// code unit, since Java finds names in it by binary search.
    func writeBlob(to parcel: inout Parcel) throws {
        parcel.append(Int32(events.count))
        parcel.append(nextIndex)
        guard !events.isEmpty else { return }
        let names = Set(events.flatMap {
            [$0.packageName, $0.className, $0.taskRootPackageName, $0.taskRootClassName].compactMap { $0 }
        })
        let pool = names.sorted { $0.utf16.lexicographicallyPrecedes($1.utf16) }
        let indices = Dictionary(uniqueKeysWithValues: pool.enumerated().map { ($1, Int32($0)) })
        func index(_ name: String?) -> Int32 {
            name.flatMap { indices[$0] } ?? -1
        }
        var list = Parcel()
        var resume = 0
        for (position, event) in events.enumerated() {
            list.append(index(event.packageName))
            list.append(index(event.className))
            list.append(event.instanceId)
            list.append(index(event.taskRootPackageName))
            list.append(index(event.taskRootClassName))
            try event.writeTail(to: &list)
            if position < nextIndex { resume = list.bytes.count }
        }
        parcel.append(Int32(pool.count))
        for name in pool { parcel.append(name) }
        parcel.append(Int32(list.bytes.count))
        parcel.append(Int32(resume))
        parcel.appendRaw(list.bytes)
    }
}

// MARK: - Shared event fields

private extension UsageEvents.Event {

    /// The type, time, the fields for the type, and the flags, which follow
    /// the names in both layouts.
    mutating func readTail(from reader: inout Parcel.Reader) throws {
        eventType = try reader.readInt32()
        timeStamp = try reader.readInt64()
        switch eventType {
        case Self.configurationChange:
            configuration = try Configuration(from: &reader)
        case Self.shortcutInvocation:
            shortcutId = try reader.readString()
        case Self.chooserAction:
            action = try reader.readString()
            contentType = try reader.readString()
            contentAnnotations = try reader.readStringArray()
        case Self.standbyBucketChanged:
            bucketAndReason = try reader.readInt32()
        case Self.notificationInterruption:
            notificationChannelId = try reader.readString()
        case Self.locusIdSet:
            locusId = try reader.readString()
        case Self.userInteraction where AndroidRelease.current >= .android15:
            if try reader.readInt32() != 0 { extras = try PersistableBundle(from: &reader) }
        default:
            break
        }
        flags = try reader.readInt32()
    }

    func writeTail(to parcel: inout Parcel) throws {
        parcel.append(eventType)
        parcel.append(timeStamp)
        switch eventType {
        case Self.configurationChange:
            guard let configuration else { throw UsageEventsError.missingConfiguration }
            try configuration.write(to: &parcel)
        case Self.shortcutInvocation:
            parcel.appendOptionalString(shortcutId)
        case Self.chooserAction:
            parcel.appendOptionalString(action)
            parcel.appendOptionalString(contentType)
            parcel.appendStringArray(contentAnnotations)
        case Self.standbyBucketChanged:
            parcel.append(bucketAndReason)
        case Self.notificationInterruption:
            parcel.appendOptionalString(notificationChannelId)
        case Self.locusIdSet:
            parcel.appendOptionalString(locusId)
        case Self.userInteraction where AndroidRelease.current >= .android15:
            if let extras {
                parcel.append(Int32(1))
                try extras.write(to: &parcel)
            } else {
                parcel.append(Int32(0))
            }
        default:
            break
        }
        parcel.append(flags)
    }
}
