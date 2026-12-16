import Binder

/// `android.app.NotificationHistory`: notifications that were shown lately,
/// newest first.
///
/// Matches `NotificationHistory.writeToParcel` for
/// ``AndroidRelease/current``: a blob holding a separate parcel, with the
/// count and the read index; then, when there are notifications, a string
/// pool, the notifications' length in bytes, where reading resumes, and the
/// notifications, whose package, channel and conversation are indices into the
/// pool.
///
/// The blob is always written in place; Java moves one over 16 KB to shared
/// memory, and reads either.
public struct NotificationHistory: BinderParcelable, Equatable, Sendable {

    /// All of them, whatever ``nextIndex`` is.
    public var notifications: [HistoricalNotification]

    /// The index of the next one to read, as `getNextNotification` advances
    /// it.
    public var nextIndex: Int32

    public init(_ notifications: [HistoricalNotification] = [], nextIndex: Int32 = 0) {
        self.notifications = notifications
        self.nextIndex = nextIndex
    }

    /// `NotificationHistory.HistoricalNotification`: one that was shown.
    public struct HistoricalNotification: Equatable, Sendable {

        public var packageName: String?
        public var channelName: String?
        public var channelId: String?

        /// The conversation's shortcut. An empty one is sent as nil.
        public var conversationId: String?
        public var uid: Int32
        public var userId: Int32

        /// Wall-clock milliseconds.
        public var postedTime: Int64
        public var title: String?
        public var text: String?

        /// Sent on Android 11 to 12.1, which need one. Later releases can read
        /// one, but never send it.
        public var icon: Icon?

        public init(
            packageName: String?, channelName: String?, channelId: String?, conversationId: String? = nil,
            uid: Int32, userId: Int32, postedTime: Int64, title: String?, text: String?, icon: Icon? = nil
        ) {
            self.packageName = packageName
            self.channelName = channelName
            self.channelId = channelId
            self.conversationId = conversationId
            self.uid = uid
            self.userId = userId
            self.postedTime = postedTime
            self.title = title
            self.text = text
            self.icon = icon
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init()
        var blob = Parcel(bytes: try reader.readBlob()).reader()
        let count = try blob.readInt32()
        nextIndex = try blob.readInt32()
        guard count > 0 else { return }
        let pool = try blob.readStringArray() ?? []
        let length = try blob.readInt32()
        _ = try blob.readInt32()  // where reading resumes, which `nextIndex` also says
        guard length >= 0 else { throw ParcelError.invalidLength(length) }
        var list = Parcel(bytes: Array(try blob.read(count: Int(length)))).reader()
        for _ in 0 ..< count {
            notifications.append(try HistoricalNotification(from: &list, pool: pool))
        }
    }

    /// The string pool is sorted as Java's `String.compareTo` sorts, by UTF-16
    /// code unit, since Java finds strings in it by binary search.
    public func write(to parcel: inout Parcel) throws {
        var blob = Parcel()
        blob.append(Int32(notifications.count))
        blob.append(nextIndex)
        if !notifications.isEmpty {
            let pool = Set(notifications.flatMap(\.pooledStrings).compactMap { $0 })
                .sorted { $0.utf16.lexicographicallyPrecedes($1.utf16) }
            let indices = Dictionary(uniqueKeysWithValues: pool.enumerated().map { ($1, Int32($0)) })
            var list = Parcel()
            var resume = 0
            for (index, notification) in notifications.enumerated() {
                try notification.write(to: &list, indices: indices)
                if index < nextIndex { resume = list.bytes.count }
            }
            blob.appendStringArray(pool)
            blob.append(Int32(list.bytes.count))
            blob.append(Int32(resume))
            blob.appendRaw(list.bytes)
        }
        parcel.appendBlob(blob.bytes)
    }
}

private extension NotificationHistory.HistoricalNotification {

    /// In the order their indices are written.
    var pooledStrings: [String?] {
        [packageName, channelName, channelId, conversationId.flatMap { $0.isEmpty ? nil : $0 }]
    }

    init(from reader: inout Parcel.Reader, pool: [String?]) throws {
        func pooled(_ index: Int32) throws -> String? {
            guard index >= 0 else { return nil }
            guard index < pool.count else { throw NotificationHistoryError.invalidStringIndex(index) }
            return pool[Int(index)]
        }
        self.init(
            packageName: try pooled(try reader.readInt32()),
            channelName: try pooled(try reader.readInt32()),
            channelId: try pooled(try reader.readInt32()),
            conversationId: try pooled(try reader.readInt32()),
            uid: try reader.readInt32(),
            userId: try reader.readInt32(),
            postedTime: try reader.readInt64(),
            title: try reader.readString(),
            text: try reader.readString()
        )
        if try AndroidRelease.current < .android13 || reader.readBool() { icon = try Icon(from: &reader) }
    }

    func write(to parcel: inout Parcel, indices: [String: Int32]) throws {
        for string in pooledStrings { parcel.append(string.flatMap { indices[$0] } ?? -1) }
        parcel.append(uid)
        parcel.append(userId)
        parcel.append(postedTime)
        if let title { parcel.append(title) } else { parcel.appendNullString() }
        if let text { parcel.append(text) } else { parcel.appendNullString() }
        if AndroidRelease.current >= .android13 {
            parcel.append(false)
        } else {
            guard let icon else { throw NotificationHistoryError.missingIcon }
            try icon.write(to: &parcel)
        }
    }
}

/// Why a ``NotificationHistory`` could not be read or written.
public enum NotificationHistoryError: Error, Equatable, Sendable {

    /// A string index is outside the string pool.
    case invalidStringIndex(Int32)

    /// A notification has no icon, which Android 11 to 12.1 need.
    case missingIcon
}
