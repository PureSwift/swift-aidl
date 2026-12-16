import Binder

/// `android.companion.virtual.sensor.VirtualSensorEvent`: a reading to send
/// from a ``VirtualSensor``.
///
/// Matches `VirtualSensorEvent.writeToParcel`, unchanged from Android 14, which
/// added it, through 16: the number of values, the values as an array, which
/// has the number again, and the time.
public struct VirtualSensorEvent: BinderParcelable, Hashable, Sendable {

    /// What each means depends on the sensor's type.
    public var values: [Float]

    /// Nanoseconds since boot.
    public var timestampNanos: Int64

    public init(values: [Float], timestampNanos: Int64) {
        self.values = values
        self.timestampNanos = timestampNanos
    }

    public init(from reader: inout Parcel.Reader) throws {
        let count = try reader.readInt32()
        values = try reader.readFloatArray() ?? []
        // Java throws too.
        guard values.count == count else { throw ParcelError.invalidLength(count) }
        timestampNanos = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(values.count))
        parcel.appendFloatArray(values)
        parcel.append(timestampNanos)
    }
}
