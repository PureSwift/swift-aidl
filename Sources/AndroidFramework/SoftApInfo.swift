import Binder

/// `android.net.wifi.SoftApInfo`: a Wi-Fi hotspot that is running.
///
/// Matches `SoftApInfo.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Changes |
/// |---|---|
/// | 11 | the frequency and bandwidth |
/// | 12 | adds the BSSID by Java class name, the Wi-Fi standard, the instance and the idle timeout |
/// | 15 | adds vendor data |
/// | 16 | adds the multi-link address by Java class name |
public struct SoftApInfo: BinderParcelable, Equatable, Sendable {

    /// In MHz, or `0` when off.
    public var frequency: Int32

    /// `CHANNEL_WIDTH_*`.
    public var bandwidth: Int32

    /// Android 12 and later, as are the next three.
    public var bssid: MacAddress?

    /// `ScanResult.WIFI_STANDARD_*`.
    public var wifiStandard: Int32 = 0

    /// Tells the access points of a bridged hotspot apart.
    public var apInstanceIdentifier: String?

    /// How long until it turns off when no one uses it, or `0` for never.
    public var idleShutdownTimeoutMillis: Int64 = 0

    /// Android 15 and later.
    public var vendorData: [OuiKeyedData] = []

    /// The address of a Wi-Fi 7 multi-link hotspot. Android 16 and later.
    public var mldAddress: MacAddress?

    public init(frequency: Int32 = 0, bandwidth: Int32 = 0) {
        self.frequency = frequency
        self.bandwidth = bandwidth
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(frequency: try reader.readInt32(), bandwidth: try reader.readInt32())
        guard release >= .android12 else { return }
        bssid = try reader.readParcelable(MacAddress.self)
        wifiStandard = try reader.readInt32()
        apInstanceIdentifier = try reader.readString()
        idleShutdownTimeoutMillis = try reader.readInt64()
        if release >= .android15 { vendorData = try reader.readParcelableList(OuiKeyedData.self) ?? [] }
        if release >= .android16 { mldAddress = try reader.readParcelable(MacAddress.self) }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(frequency)
        parcel.append(bandwidth)
        guard release >= .android12 else { return }
        try parcel.appendParcelable(bssid)
        parcel.append(wifiStandard)
        parcel.appendOptionalString(apInstanceIdentifier)
        parcel.append(idleShutdownTimeoutMillis)
        if release >= .android15 { try parcel.appendParcelableList(vendorData) }
        if release >= .android16 { try parcel.appendParcelable(mldAddress) }
    }
}
