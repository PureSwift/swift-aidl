import Binder

/// `android.os.health.TimerStat`: how often something ran, and for how long.
///
/// Matches `TimerStat.writeToParcel`, unchanged from Android 11 through 16:
/// the count as an `int32`, then the time as an `int64`.
public struct TimerStat: BinderParcelable, Hashable, Sendable {

    public var count: Int32

    /// Milliseconds.
    public var time: Int64

    public init(count: Int32 = 0, time: Int64 = 0) {
        self.count = count
        self.time = time
    }

    public init(from reader: inout Parcel.Reader) throws {
        count = try reader.readInt32()
        time = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(count)
        parcel.append(time)
    }
}
