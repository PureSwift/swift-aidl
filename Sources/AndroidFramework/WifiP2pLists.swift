import Binder

/// `android.net.wifi.p2p.WifiP2pDeviceList`: the Wi-Fi Direct devices that
/// were found.
///
/// Matches `WifiP2pDeviceList.writeToParcel`, unchanged from Android 11
/// through 16. Each is written behind its Java class name.
public struct WifiP2pDeviceList: BinderParcelable, Equatable, Sendable {

    public var devices: [WifiP2pDevice] = []

    public init(devices: [WifiP2pDevice] = []) {
        self.devices = devices
    }

    public init(from reader: inout Parcel.Reader) throws {
        devices = try reader.readParcelableArray(WifiP2pDevice.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelableArray(devices)
    }
}

/// `android.net.wifi.p2p.WifiP2pGroupList`: the Wi-Fi Direct groups that are
/// saved.
///
/// Matches `WifiP2pGroupList.writeToParcel`, unchanged from Android 11
/// through 16. Each is written behind its Java class name.
public struct WifiP2pGroupList: BinderParcelable, Equatable, Sendable {

    public var groups: [WifiP2pGroup] = []

    public init(groups: [WifiP2pGroup] = []) {
        self.groups = groups
    }

    public init(from reader: inout Parcel.Reader) throws {
        groups = try reader.readParcelableArray(WifiP2pGroup.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelableArray(groups)
    }
}
