import Binder

/// `android.net.wifi.WifiNetworkSpecifier`: which Wi-Fi network an app asks
/// to connect to.
///
/// Matches `WifiNetworkSpecifier.writeToParcel` for
/// ``AndroidRelease/current``.
public struct WifiNetworkSpecifier: BinderParcelable, Equatable, Sendable {

    public var ssidPattern: PatternMatcher?

    /// The address to match, where ``bssidMask`` has ones.
    public var bssidPattern: MacAddress?

    public var bssidMask: MacAddress?

    /// `ScanResult.WIFI_BAND_*`, or `-1` for any. Android 12 and later.
    public var band: Int32 = -1

    /// How to connect: the security and credentials.
    public var wifiConfiguration: WifiConfiguration?

    /// In MHz, or none for any. Android 14 and later.
    public var channelFrequencies: [Int32] = []

    /// Connect next to the main network. Android 16 and later.
    public var prefersSecondaryConnection = false

    public init(
        ssidPattern: PatternMatcher?, bssidPattern: MacAddress?, bssidMask: MacAddress?,
        wifiConfiguration: WifiConfiguration?
    ) {
        self.ssidPattern = ssidPattern
        self.bssidPattern = bssidPattern
        self.bssidMask = bssidMask
        self.wifiConfiguration = wifiConfiguration
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        ssidPattern = try reader.readParcelable(PatternMatcher.self)
        bssidPattern = try reader.readParcelable(MacAddress.self)
        bssidMask = try reader.readParcelable(MacAddress.self)
        if release >= .android12 { band = try reader.readInt32() }
        wifiConfiguration = try reader.readParcelable(WifiConfiguration.self)
        if release >= .android14 { channelFrequencies = try reader.readInt32Array() ?? [] }
        if release >= .android16 { prefersSecondaryConnection = try reader.readBool() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try parcel.appendParcelable(ssidPattern)
        try parcel.appendParcelable(bssidPattern)
        try parcel.appendParcelable(bssidMask)
        if release >= .android12 { parcel.append(band) }
        try parcel.appendParcelable(wifiConfiguration)
        if release >= .android14 { parcel.appendInt32Array(channelFrequencies) }
        if release >= .android16 { parcel.append(prefersSecondaryConnection) }
    }
}
