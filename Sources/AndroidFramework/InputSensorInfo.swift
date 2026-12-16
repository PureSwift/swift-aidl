import Binder

/// `android.hardware.input.InputSensorInfo`: a sensor in an input device, such
/// as a game controller's gyroscope.
///
/// Matches `InputSensorInfo.writeToParcel`, unchanged from Android 12, which
/// added it, through 16. The fields are those of `android.hardware.Sensor`.
public struct InputSensorInfo: BinderParcelable, Hashable, Sendable {

    public var name: String
    public var vendor: String
    public var version: Int32
    public var handle: Int32

    /// `Sensor.TYPE_*`.
    public var type: Int32

    /// In the sensor's unit, as is ``resolution``.
    public var maxRange: Float = 0
    public var resolution: Float = 0

    /// In mA.
    public var power: Float = 0

    /// In microseconds, or `0` if it reports only changes.
    public var minDelay: Int32 = 0

    public var fifoReservedEventCount: Int32 = 0
    public var fifoMaxEventCount: Int32 = 0

    /// `Sensor.STRING_TYPE_*`.
    public var stringType: String

    /// Empty for none.
    public var requiredPermission = ""

    /// In microseconds.
    public var maxDelay: Int32 = 0

    public var flags: Int32 = 0
    public var id: Int32

    public init(
        name: String, vendor: String, version: Int32 = 0, handle: Int32 = 0, type: Int32, stringType: String,
        id: Int32 = 0
    ) {
        self.name = name
        self.vendor = vendor
        self.version = version
        self.handle = handle
        self.type = type
        self.stringType = stringType
        self.id = id
    }

    public init(from reader: inout Parcel.Reader) throws {
        name = try Self.readText(from: &reader)
        vendor = try Self.readText(from: &reader)
        version = try reader.readInt32()
        handle = try reader.readInt32()
        type = try reader.readInt32()
        maxRange = try reader.readFloat()
        resolution = try reader.readFloat()
        power = try reader.readFloat()
        minDelay = try reader.readInt32()
        fifoReservedEventCount = try reader.readInt32()
        fifoMaxEventCount = try reader.readInt32()
        stringType = try Self.readText(from: &reader)
        requiredPermission = try Self.readText(from: &reader)
        maxDelay = try reader.readInt32()
        flags = try reader.readInt32()
        id = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(name)
        parcel.append(vendor)
        parcel.append(version)
        parcel.append(handle)
        parcel.append(type)
        parcel.appendFloat(maxRange)
        parcel.appendFloat(resolution)
        parcel.appendFloat(power)
        parcel.append(minDelay)
        parcel.append(fifoReservedEventCount)
        parcel.append(fifoMaxEventCount)
        parcel.append(stringType)
        parcel.append(requiredPermission)
        parcel.append(maxDelay)
        parcel.append(flags)
        parcel.append(id)
    }

    /// Java fails on null.
    private static func readText(from reader: inout Parcel.Reader) throws -> String {
        guard let text = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        return text
    }
}
