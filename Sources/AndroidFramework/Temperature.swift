import Binder

/// `android.os.Temperature`: a temperature reading from a thermal sensor.
///
/// Matches `Temperature.writeToParcel`, unchanged from Android 11 through
/// 16: the value as a `float`, the sensor type as an `int32`, the name as a
/// string, then the throttling status as an `int32`.
public struct Temperature: BinderParcelable, Hashable, Sendable {

    /// The temperature, in degrees Celsius.
    public var value: Float

    /// `TYPE_*`, such as `TYPE_CPU` (`0`) or `TYPE_SKIN` (`3`).
    public var type: Int32

    public var name: String?

    /// `THROTTLING_*`, from `THROTTLING_NONE` (`0`) to `THROTTLING_SHUTDOWN`
    /// (`6`).
    public var status: Int32

    public init(value: Float, type: Int32, name: String?, status: Int32) {
        self.value = value
        self.type = type
        self.name = name
        self.status = status
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            value: try reader.readFloat(), type: try reader.readInt32(), name: try reader.readString(),
            status: try reader.readInt32()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendFloat(value)
        parcel.append(type)
        parcel.appendOptionalString(name)
        parcel.append(status)
    }
}
