import Binder

/// `android.content.SyncStatusInfo`: how the syncs of one account and
/// authority have gone.
///
/// Matches `SyncStatusInfo.writeToParcel`, unchanged from Android 11 through
/// 16, all of which write version 6 of its layout. Older versions, which Java
/// still reads from its own files, throw ``SyncStatusInfoError``.
public struct SyncStatusInfo: BinderParcelable, Hashable, Sendable {

    /// How many syncs ran, by what started them and how they ended.
    public struct Stats: Hashable, Sendable {

        /// Milliseconds.
        public var totalElapsedTime: Int64 = 0
        public var syncCount: Int32 = 0
        public var pollCount: Int32 = 0
        public var otherCount: Int32 = 0
        public var localCount: Int32 = 0
        public var userCount: Int32 = 0
        public var periodicCount: Int32 = 0
        public var feedCount: Int32 = 0
        public var failureCount: Int32 = 0
        public var cancelCount: Int32 = 0

        public init() {}
    }

    /// Something that happened to a sync.
    public struct Event: Hashable, Sendable {

        /// Milliseconds since the Unix epoch.
        public var time: Int64
        public var message: String?

        public init(time: Int64, message: String?) {
            self.time = time
            self.message = message
        }
    }

    /// `VERSION`.
    static let version: Int32 = 6

    /// `SOURCE_COUNT`, the length of the two arrays by source.
    static let sourceCount = 6

    public var authorityId: Int32
    public var totalStats = Stats()
    public var todayStats = Stats()
    public var yesterdayStats = Stats()
    public var lastTodayResetTime: Int64 = 0

    /// Milliseconds since the Unix epoch, or `0` for never, like the others.
    public var lastSuccessTime: Int64 = 0

    /// `SyncStorageEngine.SOURCE_*`.
    public var lastSuccessSource: Int32 = 0
    public var lastFailureTime: Int64 = 0
    public var lastFailureSource: Int32 = 0
    public var lastFailureMessage: String?

    /// When the syncs since the last success started failing.
    public var initialFailureTime: Int64 = 0
    public var isPending = false
    public var isInitialize = false
    public var periodicSyncTimes: [Int64]?
    public var lastEvents: [Event] = []

    /// The last success by source. Java refuses any length but six.
    public var lastSuccessTimesBySource = [Int64](repeating: 0, count: sourceCount)

    /// The last failure by source. Java refuses any length but six.
    public var lastFailureTimesBySource = [Int64](repeating: 0, count: sourceCount)

    public init(authorityId: Int32) {
        self.authorityId = authorityId
    }

    public init(from reader: inout Parcel.Reader) throws {
        let version = try reader.readInt32()
        guard version == Self.version else { throw SyncStatusInfoError.unsupportedVersion(version) }
        authorityId = try reader.readInt32()
        totalStats.totalElapsedTime = try reader.readInt64()
        totalStats.syncCount = try reader.readInt32()
        totalStats.pollCount = try reader.readInt32()
        totalStats.otherCount = try reader.readInt32()
        totalStats.localCount = try reader.readInt32()
        totalStats.userCount = try reader.readInt32()
        lastSuccessTime = try reader.readInt64()
        lastSuccessSource = try reader.readInt32()
        lastFailureTime = try reader.readInt64()
        lastFailureSource = try reader.readInt32()
        lastFailureMessage = try reader.readString()
        initialFailureTime = try reader.readInt64()
        isPending = try reader.readInt32() != 0
        isInitialize = try reader.readInt32() != 0
        periodicSyncTimes = try reader.readInt64Array()
        lastEvents = try reader.readArray { Event(time: try $0.readInt64(), message: try $0.readString()) } ?? []
        totalStats.periodicCount = try reader.readInt32()
        totalStats.feedCount = try reader.readInt32()
        totalStats.failureCount = try reader.readInt32()
        totalStats.cancelCount = try reader.readInt32()
        lastTodayResetTime = try reader.readInt64()
        todayStats = try Stats(from: &reader)
        yesterdayStats = try Stats(from: &reader)
        lastSuccessTimesBySource = try Self.readTimesBySource(from: &reader)
        lastFailureTimesBySource = try Self.readTimesBySource(from: &reader)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Self.version)
        parcel.append(authorityId)
        parcel.append(totalStats.totalElapsedTime)
        parcel.append(totalStats.syncCount)
        parcel.append(totalStats.pollCount)
        parcel.append(totalStats.otherCount)
        parcel.append(totalStats.localCount)
        parcel.append(totalStats.userCount)
        parcel.append(lastSuccessTime)
        parcel.append(lastSuccessSource)
        parcel.append(lastFailureTime)
        parcel.append(lastFailureSource)
        parcel.appendOptionalString(lastFailureMessage)
        parcel.append(initialFailureTime)
        parcel.append(Int32(isPending ? 1 : 0))
        parcel.append(Int32(isInitialize ? 1 : 0))
        parcel.appendInt64Array(periodicSyncTimes)
        parcel.append(Int32(lastEvents.count))
        for event in lastEvents {
            parcel.append(event.time)
            parcel.appendOptionalString(event.message)
        }
        parcel.append(totalStats.periodicCount)
        parcel.append(totalStats.feedCount)
        parcel.append(totalStats.failureCount)
        parcel.append(totalStats.cancelCount)
        parcel.append(lastTodayResetTime)
        todayStats.write(to: &parcel)
        yesterdayStats.write(to: &parcel)
        for times in [lastSuccessTimesBySource, lastFailureTimesBySource] {
            guard times.count == Self.sourceCount else { throw ParcelError.invalidLength(Int32(times.count)) }
            parcel.appendInt64Array(times)
        }
    }

    private static func readTimesBySource(from reader: inout Parcel.Reader) throws -> [Int64] {
        let times = try reader.readInt64Array()
        guard let times, times.count == sourceCount else { throw ParcelError.invalidLength(Int32(times?.count ?? -1)) }
        return times
    }
}

/// `SyncStatusInfo.Stats.writeToParcel`, for today and yesterday.
private extension SyncStatusInfo.Stats {

    init(from reader: inout Parcel.Reader) throws {
        self.init()
        totalElapsedTime = try reader.readInt64()
        syncCount = try reader.readInt32()
        pollCount = try reader.readInt32()
        otherCount = try reader.readInt32()
        localCount = try reader.readInt32()
        userCount = try reader.readInt32()
        periodicCount = try reader.readInt32()
        feedCount = try reader.readInt32()
        failureCount = try reader.readInt32()
        cancelCount = try reader.readInt32()
    }

    func write(to parcel: inout Parcel) {
        parcel.append(totalElapsedTime)
        for count in [
            syncCount, pollCount, otherCount, localCount, userCount, periodicCount, feedCount, failureCount, cancelCount,
        ] {
            parcel.append(count)
        }
    }
}

/// A ``SyncStatusInfo`` that cannot be read.
public enum SyncStatusInfoError: Error, Equatable, Sendable {

    /// Written by a version of Android before 11.
    case unsupportedVersion(Int32)
}
