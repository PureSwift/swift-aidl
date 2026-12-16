import Binder

/// `android.app.time.ExternalTimeSuggestion`: the time from a source outside
/// the device, such as a car.
///
/// Matches `ExternalTimeSuggestion.writeToParcel` for
/// ``AndroidRelease/current``. Before Android 14, the time is a
/// `TimestampedValue<Long>`. Added in Android 12.
public struct ExternalTimeSuggestion: BinderParcelable, Hashable, Sendable {

    /// Java does not allow nil.
    public var unixEpochTime: UnixEpochTime?

    /// Where the suggestion came from, for logs.
    public var debugInfo: [String]?

    public init(unixEpochTime: UnixEpochTime?, debugInfo: [String]? = nil) {
        self.unixEpochTime = unixEpochTime
        self.debugInfo = debugInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        unixEpochTime = try reader.readUnixEpochTime()
        debugInfo = try reader.readStringValueList()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendUnixEpochTime(unixEpochTime)
        try parcel.appendStringValueList(debugInfo)
    }
}
