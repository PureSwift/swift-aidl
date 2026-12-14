import Binder

/// `android.os.ParcelDuration`: a `java.time.Duration`. Added in Android 12.
///
/// Matches `ParcelDuration.writeToParcel`, unchanged from Android 12 through
/// 16: the seconds as an `int64`, then the nanoseconds as an `int32`.
public struct ParcelDuration: BinderParcelable, Hashable, Sendable {

    public var seconds: Int64

    /// From `0` to `999_999_999`, added to ``seconds`` even when those are
    /// negative.
    public var nanoseconds: Int32

    public init(seconds: Int64, nanoseconds: Int32 = 0) {
        self.seconds = seconds
        self.nanoseconds = nanoseconds
    }

    public init(from reader: inout Parcel.Reader) throws {
        seconds = try reader.readInt64()
        nanoseconds = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(seconds)
        parcel.append(nanoseconds)
    }
}
