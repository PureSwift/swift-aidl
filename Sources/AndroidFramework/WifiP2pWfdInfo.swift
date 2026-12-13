import Binder

/// `android.net.wifi.p2p.WifiP2pWfdInfo`: a peer's Wi-Fi Display
/// capabilities.
///
/// Matches `WifiP2pWfdInfo.writeToParcel` for ``AndroidRelease/current``:
/// whether Wi-Fi Display is enabled (`1` when it is), the device info, the
/// control port and the maximum throughput, then, from Android 12, the R2
/// device info; each an `int32`.
public struct WifiP2pWfdInfo: BinderParcelable, Hashable, Sendable {

    public var isEnabled: Bool
    public var deviceInfo: Int32
    public var controlPort: Int32
    public var maxThroughput: Int32

    /// The Wi-Fi Display R2 device info. Not written before Android 12.
    public var r2DeviceInfo: Int32

    public init(
        isEnabled: Bool = false, deviceInfo: Int32 = 0, controlPort: Int32 = 0, maxThroughput: Int32 = 0,
        r2DeviceInfo: Int32 = 0
    ) {
        self.isEnabled = isEnabled
        self.deviceInfo = deviceInfo
        self.controlPort = controlPort
        self.maxThroughput = maxThroughput
        self.r2DeviceInfo = r2DeviceInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.isEnabled = try reader.readInt32() == 1
        self.deviceInfo = try reader.readInt32()
        self.controlPort = try reader.readInt32()
        self.maxThroughput = try reader.readInt32()
        self.r2DeviceInfo = AndroidRelease.current >= .android12 ? try reader.readInt32() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(isEnabled ? 1 : 0))
        parcel.append(deviceInfo)
        parcel.append(controlPort)
        parcel.append(maxThroughput)
        if AndroidRelease.current >= .android12 { parcel.append(r2DeviceInfo) }
    }
}
