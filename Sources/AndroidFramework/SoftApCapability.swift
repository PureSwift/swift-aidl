import Binder

/// `android.net.wifi.SoftApCapability`: what Wi-Fi hotspots the device can
/// make.
///
/// Matches `SoftApCapability.writeToParcel` for ``AndroidRelease/current``.
public struct SoftApCapability: BinderParcelable, Hashable, Sendable {

    /// `SOFTAP_FEATURE_*` bits.
    public var supportedFeatures: Int64

    public var maximumSupportedClientNumber: Int32 = 0

    /// Android 12 and later.
    public var supportedChannels24GHz: [Int32] = []

    /// Android 12 and later.
    public var supportedChannels5GHz: [Int32] = []

    /// Android 12 and later.
    public var supportedChannels6GHz: [Int32] = []

    /// Android 12 and later.
    public var supportedChannels60GHz: [Int32] = []

    /// The country that the driver is set to. Android 13 and later.
    public var countryCode: String?

    public init(supportedFeatures: Int64) {
        self.supportedFeatures = supportedFeatures
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        supportedFeatures = try reader.readInt64()
        maximumSupportedClientNumber = try reader.readInt32()
        if release >= .android12 {
            supportedChannels24GHz = try reader.readInt32Array() ?? []
            supportedChannels5GHz = try reader.readInt32Array() ?? []
            supportedChannels6GHz = try reader.readInt32Array() ?? []
            supportedChannels60GHz = try reader.readInt32Array() ?? []
        }
        if release >= .android13 { countryCode = try reader.readString() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(supportedFeatures)
        parcel.append(maximumSupportedClientNumber)
        if release >= .android12 {
            parcel.appendInt32Array(supportedChannels24GHz)
            parcel.appendInt32Array(supportedChannels5GHz)
            parcel.appendInt32Array(supportedChannels6GHz)
            parcel.appendInt32Array(supportedChannels60GHz)
        }
        if release >= .android13 { parcel.appendOptionalString(countryCode) }
    }
}
