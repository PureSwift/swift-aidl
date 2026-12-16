import Binder

/// `android.net.wifi.aware.Characteristics`: the limits of Wi-Fi Aware on the
/// device.
///
/// Matches `Characteristics.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct WifiAwareCharacteristics: BinderParcelable, Equatable, Sendable {

    /// By the names that Java's class has as `KEY_*`.
    public var characteristics: Bundle?

    public init(characteristics: Bundle?) {
        self.characteristics = characteristics
    }

    public init(from reader: inout Parcel.Reader) throws {
        characteristics = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendBundle(characteristics)
    }
}

/// `android.net.wifi.aware.ConfigRequest`: how to join a Wi-Fi Aware cluster.
///
/// Matches `ConfigRequest.writeToParcel` for ``AndroidRelease/current``.
public struct WifiAwareConfigRequest: BinderParcelable, Equatable, Sendable {

    public var supports5GHzBand = false
    public var supports6GHzBand = false

    /// From `0` to `254`: how much to prefer being the master.
    public var masterPreference: Int32 = 0

    /// The range of cluster IDs to join.
    public var clusterLow: Int32 = 0

    public var clusterHigh: Int32 = 0xFFFF

    /// For 2.4, 5 and 6 GHz, or `-1` for the default.
    public var discoveryWindowInterval: [Int32] = [-1, -1, -1]

    /// Android 15 and later.
    public var vendorData: [OuiKeyedData] = []

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        supports5GHzBand = try reader.readBool()
        supports6GHzBand = try reader.readBool()
        masterPreference = try reader.readInt32()
        clusterLow = try reader.readInt32()
        clusterHigh = try reader.readInt32()
        discoveryWindowInterval = try reader.readInt32Array() ?? []
        if release >= .android15 { vendorData = try reader.readParcelableList(OuiKeyedData.self) ?? [] }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(supports5GHzBand)
        parcel.append(supports6GHzBand)
        parcel.append(masterPreference)
        parcel.append(clusterLow)
        parcel.append(clusterHigh)
        parcel.appendInt32Array(discoveryWindowInterval)
        if release >= .android15 { try parcel.appendParcelableList(vendorData) }
    }
}
