import Binder

/// `android.companion.WifiDeviceFilter`: which Wi-Fi networks an
/// ``AssociationRequest`` offers.
///
/// Matches `WifiDeviceFilter.writeToParcel`, unchanged from Android 11 through
/// 16: `1` for a pattern and `2` for a BSSID as a byte, which takes an
/// `int32`, the pattern as a string, then the BSSID, only if there is one, and
/// its mask with `writeTypedObject`.
public struct WifiDeviceFilter: BinderParcelable, Hashable, Sendable {

    /// A Java regular expression for the SSID.
    public var namePattern: String?
    public var bssid: MacAddress?

    /// Which bits of ``bssid`` to compare. Java does not allow nil, and uses
    /// `ff:ff:ff:ff:ff:ff` for all of them.
    public var bssidMask: MacAddress?

    public init(namePattern: String? = nil, bssid: MacAddress? = nil, bssidMask: MacAddress?) {
        self.namePattern = namePattern
        self.bssid = bssid
        self.bssidMask = bssidMask
    }

    public init(from reader: inout Parcel.Reader) throws {
        let flags = try reader.readInt32()
        namePattern = try reader.readString()
        bssid = flags & 2 != 0 ? try reader.readPresent(MacAddress.self) : nil
        bssidMask = try reader.readPresent(MacAddress.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32((namePattern == nil ? 0 : 1) | (bssid == nil ? 0 : 2)))
        parcel.appendOptionalString(namePattern)
        if let bssid { try parcel.appendPresent(bssid) }
        try parcel.appendPresent(bssidMask)
    }
}
