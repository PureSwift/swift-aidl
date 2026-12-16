import Binder

/// `android.bluetooth.BluetoothHidDeviceAppQosSettings`: the L2CAP quality of
/// service that an app acting as a Bluetooth keyboard, mouse or the like asks
/// for.
///
/// Matches `BluetoothHidDeviceAppQosSettings.writeToParcel`, unchanged from
/// Android 11 through 16. Java's `MAX` is `-1`.
public struct BluetoothHidDeviceAppQosSettings: BinderParcelable, Hashable, Sendable {

    /// `SERVICE_*`: `0` no traffic, `1` best effort, `2` guaranteed.
    public var serviceType: Int32

    /// In bytes per second.
    public var tokenRate: Int32

    /// In bytes.
    public var tokenBucketSize: Int32

    /// In bytes per second.
    public var peakBandwidth: Int32

    public var latencyMicros: Int32
    public var delayVariationMicros: Int32

    public init(
        serviceType: Int32 = 1, tokenRate: Int32 = 0, tokenBucketSize: Int32 = 0, peakBandwidth: Int32 = 0,
        latencyMicros: Int32 = -1, delayVariationMicros: Int32 = -1
    ) {
        self.serviceType = serviceType
        self.tokenRate = tokenRate
        self.tokenBucketSize = tokenBucketSize
        self.peakBandwidth = peakBandwidth
        self.latencyMicros = latencyMicros
        self.delayVariationMicros = delayVariationMicros
    }

    public init(from reader: inout Parcel.Reader) throws {
        serviceType = try reader.readInt32()
        tokenRate = try reader.readInt32()
        tokenBucketSize = try reader.readInt32()
        peakBandwidth = try reader.readInt32()
        latencyMicros = try reader.readInt32()
        delayVariationMicros = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(serviceType)
        parcel.append(tokenRate)
        parcel.append(tokenBucketSize)
        parcel.append(peakBandwidth)
        parcel.append(latencyMicros)
        parcel.append(delayVariationMicros)
    }
}
