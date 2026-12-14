import Binder

/// `android.net.wifi.aware.AwarePairingConfig`: how a Wi-Fi Aware session
/// pairs with peers. Added in Android 14.
///
/// Matches `AwarePairingConfig.writeToParcel` for ``AndroidRelease/current``:
/// the three flags and the bootstrapping methods as `int32`s, then, from
/// Android 16, the cipher suites.
public struct AwarePairingConfig: BinderParcelable, Hashable, Sendable {

    public var isPairingSetupEnabled: Bool
    public var isPairingCacheEnabled: Bool
    public var isPairingVerificationEnabled: Bool

    /// `PAIRING_BOOTSTRAPPING_*` bits.
    public var bootstrappingMethods: Int32

    /// `Characteristics.WIFI_AWARE_CIPHER_SUITE_*` bits, by default
    /// `WIFI_AWARE_CIPHER_SUITE_NCS_PK_PASN_128`. Not written before Android
    /// 16.
    public var cipherSuites: Int32

    public init(
        isPairingSetupEnabled: Bool = false, isPairingCacheEnabled: Bool = false,
        isPairingVerificationEnabled: Bool = false, bootstrappingMethods: Int32 = 0,
        cipherSuites: Int32 = 1 << 4
    ) {
        self.isPairingSetupEnabled = isPairingSetupEnabled
        self.isPairingCacheEnabled = isPairingCacheEnabled
        self.isPairingVerificationEnabled = isPairingVerificationEnabled
        self.bootstrappingMethods = bootstrappingMethods
        self.cipherSuites = cipherSuites
    }

    public init(from reader: inout Parcel.Reader) throws {
        isPairingSetupEnabled = try reader.readBool()
        isPairingCacheEnabled = try reader.readBool()
        isPairingVerificationEnabled = try reader.readBool()
        bootstrappingMethods = try reader.readInt32()
        cipherSuites = AndroidRelease.current >= .android16 ? try reader.readInt32() : 1 << 4
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(isPairingSetupEnabled)
        parcel.append(isPairingCacheEnabled)
        parcel.append(isPairingVerificationEnabled)
        parcel.append(bootstrappingMethods)
        if AndroidRelease.current >= .android16 { parcel.append(cipherSuites) }
    }
}
