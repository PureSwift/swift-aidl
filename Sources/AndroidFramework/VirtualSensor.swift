import Binder

/// `android.companion.virtual.sensor.VirtualSensor`: a sensor of a virtual
/// device, such as a streamed one's accelerometer.
///
/// Matches `VirtualSensor.writeToParcel` for ``AndroidRelease/current``, from
/// Android 14, which added it: the handle, type, name, device and token;
/// Android 16 adds the flags after the name.
public struct VirtualSensor: BinderParcelable, Sendable {

    /// Identifies the sensor to the sensor service.
    public var handle: Int32

    /// `Sensor.TYPE_*`.
    public var type: Int32

    public var name: String?

    /// `Sensor.FLAG_*`, and the reporting mode. Android 16 and later.
    public var flags: Int32 = 0

    /// The `IVirtualDevice` the sensor belongs to.
    public var virtualDevice: (any IBinder)?

    /// Identifies the sensor to the virtual device.
    public var token: (any IBinder)?

    public init(handle: Int32, type: Int32, name: String?, virtualDevice: (any IBinder)?, token: (any IBinder)?) {
        self.handle = handle
        self.type = type
        self.name = name
        self.virtualDevice = virtualDevice
        self.token = token
    }

    public init(from reader: inout Parcel.Reader) throws {
        handle = try reader.readInt32()
        type = try reader.readInt32()
        name = try reader.readString8()
        if AndroidRelease.current >= .android16 { flags = try reader.readInt32() }
        virtualDevice = try reader.readStrongBinder()
        token = try reader.readStrongBinder()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(handle)
        parcel.append(type)
        parcel.appendString8(name)
        if AndroidRelease.current >= .android16 { parcel.append(flags) }
        parcel.appendStrongBinder(virtualDevice)
        parcel.appendStrongBinder(token)
    }
}

extension VirtualSensor: Equatable {

    /// Equal when they hold the same binder objects and their fields match.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.handle == rhs.handle && lhs.type == rhs.type && lhs.name == rhs.name && lhs.flags == rhs.flags
            && lhs.virtualDevice === rhs.virtualDevice && lhs.token === rhs.token
    }
}
