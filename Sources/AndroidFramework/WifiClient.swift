import Binder

/// `android.net.wifi.WifiClient`: a device connected to a Wi-Fi hotspot.
///
/// Matches `WifiClient.writeToParcel` for ``AndroidRelease/current``: the
/// address by Java class name, then, from Android 12, the instance it is
/// connected to and, from 16, why it disconnected.
public struct WifiClient: BinderParcelable, Hashable, Sendable {

    public var macAddress: MacAddress?

    /// The ``SoftApInfo/apInstanceIdentifier`` of the access point. Android 12
    /// and later.
    public var apInstanceIdentifier: String?

    /// `DeauthenticationReasonCode.REASON_*`. Android 16 and later.
    public var disconnectReason: Int32

    public init(macAddress: MacAddress, apInstanceIdentifier: String? = nil, disconnectReason: Int32 = 0) {
        self.macAddress = macAddress
        self.apInstanceIdentifier = apInstanceIdentifier
        self.disconnectReason = disconnectReason
    }

    public init(from reader: inout Parcel.Reader) throws {
        macAddress = try reader.readParcelable(MacAddress.self)
        apInstanceIdentifier = AndroidRelease.current >= .android12 ? try reader.readString() : nil
        disconnectReason = AndroidRelease.current >= .android16 ? try reader.readInt32() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(macAddress)
        if AndroidRelease.current >= .android12 { parcel.appendOptionalString(apInstanceIdentifier) }
        if AndroidRelease.current >= .android16 { parcel.append(disconnectReason) }
    }
}
