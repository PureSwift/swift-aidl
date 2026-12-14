import Binder

/// `android.net.wifi.aware.WifiAwareDataPathSecurityConfig`: how to secure a
/// Wi-Fi Aware data path. Added in Android 13.
///
/// Matches `WifiAwareDataPathSecurityConfig.writeToParcel`, unchanged from
/// Android 13 through 16: the PMK as a byte array, the passphrase as a
/// string, the PMK id as a byte array, then the cipher suite as an `int32`.
public struct WifiAwareDataPathSecurityConfig: BinderParcelable, Hashable, Sendable {

    /// The pairwise master key, 32 bytes.
    public var pmk: [UInt8]?
    public var passphrase: String?

    /// 16 bytes.
    public var pmkId: [UInt8]?

    /// One of `Characteristics.WIFI_AWARE_CIPHER_SUITE_*`.
    public var cipherSuite: Int32

    public init(pmk: [UInt8]? = nil, passphrase: String? = nil, pmkId: [UInt8]? = nil, cipherSuite: Int32) {
        self.pmk = pmk
        self.passphrase = passphrase
        self.pmkId = pmkId
        self.cipherSuite = cipherSuite
    }

    public init(from reader: inout Parcel.Reader) throws {
        pmk = try reader.readBytes()
        passphrase = try reader.readString()
        pmkId = try reader.readBytes()
        cipherSuite = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        if let pmk { parcel.append(bytes: pmk) } else { parcel.appendNullBytes() }
        parcel.appendOptionalString(passphrase)
        if let pmkId { parcel.append(bytes: pmkId) } else { parcel.appendNullBytes() }
        parcel.append(cipherSuite)
    }
}
