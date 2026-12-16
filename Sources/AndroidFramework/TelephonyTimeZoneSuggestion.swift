import Binder

/// `android.app.timezonedetector.TelephonyTimeZoneSuggestion`: the time zone
/// from a mobile network.
///
/// Matches `TelephonyTimeZoneSuggestion.writeToParcel`, unchanged from
/// Android 11 through 16.
public struct TelephonyTimeZoneSuggestion: BinderParcelable, Hashable, Sendable {

    /// The SIM slot.
    public var slotIndex: Int32

    /// Such as `"Europe/London"`, or nil to withdraw an earlier one.
    public var zoneId: String?

    /// `TelephonyTimeZoneSuggestion.MATCH_TYPE_*`.
    public var matchType: Int32 = 0

    /// `TelephonyTimeZoneSuggestion.QUALITY_*`.
    public var quality: Int32 = 0

    /// Where the suggestion came from, for logs.
    public var debugInfo: [String]?

    public init(
        slotIndex: Int32, zoneId: String?, matchType: Int32 = 0, quality: Int32 = 0,
        debugInfo: [String]? = nil
    ) {
        self.slotIndex = slotIndex
        self.zoneId = zoneId
        self.matchType = matchType
        self.quality = quality
        self.debugInfo = debugInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        slotIndex = try reader.readInt32()
        zoneId = try reader.readString()
        matchType = try reader.readInt32()
        quality = try reader.readInt32()
        debugInfo = try reader.readStringValueList()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(slotIndex)
        parcel.appendOptionalString(zoneId)
        parcel.append(matchType)
        parcel.append(quality)
        try parcel.appendStringValueList(debugInfo)
    }
}
