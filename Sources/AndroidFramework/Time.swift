import Binder

/// `android.hardware.display.Time`: a time of day, as the night display
/// schedule uses it.
///
/// Matches `Time.writeToParcel`, unchanged from Android 11 through 16: the
/// hour, minute, second and nanosecond, each an `int32`.
public struct Time: BinderParcelable, Hashable, Sendable {

    public var hour: Int32
    public var minute: Int32
    public var second: Int32
    public var nanosecond: Int32

    public init(hour: Int32, minute: Int32, second: Int32 = 0, nanosecond: Int32 = 0) {
        self.hour = hour
        self.minute = minute
        self.second = second
        self.nanosecond = nanosecond
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            hour: try reader.readInt32(), minute: try reader.readInt32(),
            second: try reader.readInt32(), nanosecond: try reader.readInt32()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(hour)
        parcel.append(minute)
        parcel.append(second)
        parcel.append(nanosecond)
    }
}
