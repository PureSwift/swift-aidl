import Binder

/// `android.app.timedetector.TelephonyTimeSuggestion`: the time from a mobile
/// network.
///
/// Matches `TelephonyTimeSuggestion.writeToParcel` for
/// ``AndroidRelease/current``. Before Android 14, the time is a
/// `TimestampedValue<Long>`.
public struct TelephonyTimeSuggestion: BinderParcelable, Hashable, Sendable {

    /// The SIM slot.
    public var slotIndex: Int32

    /// Or nil to withdraw an earlier one.
    public var unixEpochTime: UnixEpochTime?

    /// Where the suggestion came from, for logs.
    public var debugInfo: [String]?

    public init(slotIndex: Int32, unixEpochTime: UnixEpochTime?, debugInfo: [String]? = nil) {
        self.slotIndex = slotIndex
        self.unixEpochTime = unixEpochTime
        self.debugInfo = debugInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        slotIndex = try reader.readInt32()
        unixEpochTime = try reader.readUnixEpochTime()
        debugInfo = try reader.readStringValueList()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(slotIndex)
        try parcel.appendUnixEpochTime(unixEpochTime)
        try parcel.appendStringValueList(debugInfo)
    }
}
