import Binder

/// `android.net.wifi.aware.AwareParams`: settings for Wi-Fi Aware.
///
/// Matches `AwareParams.writeToParcel`, unchanged from Android 13, which
/// added it, through 16.
public struct AwareParams: BinderParcelable, Hashable, Sendable {

    /// The discovery window intervals, or `-1`, as for the others, to leave
    /// as they are.
    public var discoveryWindow24GHz: Int32 = -1

    public var discoveryWindow5GHz: Int32 = -1
    public var discoveryWindow6GHz: Int32 = -1
    public var discoveryBeaconIntervalMillis: Int32 = -1
    public var discoverySpatialStreams: Int32 = -1
    public var isDiscoveryWindowEarlyTerminationEnabled = false
    public var macRandomizationIntervalSeconds: Int32 = -1

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        discoveryWindow24GHz = try reader.readInt32()
        discoveryWindow5GHz = try reader.readInt32()
        discoveryWindow6GHz = try reader.readInt32()
        discoveryBeaconIntervalMillis = try reader.readInt32()
        discoverySpatialStreams = try reader.readInt32()
        isDiscoveryWindowEarlyTerminationEnabled = try reader.readBool()
        macRandomizationIntervalSeconds = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(discoveryWindow24GHz)
        parcel.append(discoveryWindow5GHz)
        parcel.append(discoveryWindow6GHz)
        parcel.append(discoveryBeaconIntervalMillis)
        parcel.append(discoverySpatialStreams)
        parcel.append(isDiscoveryWindowEarlyTerminationEnabled)
        parcel.append(macRandomizationIntervalSeconds)
    }
}

/// `android.net.wifi.aware.AwareResources`: how much more Wi-Fi Aware can do
/// at once.
///
/// Matches `AwareResources.writeToParcel`, unchanged from Android 12, which
/// added it, through 16.
public struct AwareResources: BinderParcelable, Hashable, Sendable {

    public var availableDataPaths: Int32
    public var availablePublishSessions: Int32
    public var availableSubscribeSessions: Int32

    public init(availableDataPaths: Int32, availablePublishSessions: Int32, availableSubscribeSessions: Int32) {
        self.availableDataPaths = availableDataPaths
        self.availablePublishSessions = availablePublishSessions
        self.availableSubscribeSessions = availableSubscribeSessions
    }

    public init(from reader: inout Parcel.Reader) throws {
        availableDataPaths = try reader.readInt32()
        availablePublishSessions = try reader.readInt32()
        availableSubscribeSessions = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(availableDataPaths)
        parcel.append(availablePublishSessions)
        parcel.append(availableSubscribeSessions)
    }
}
