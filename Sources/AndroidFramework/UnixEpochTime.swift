import Binder

/// `android.app.time.UnixEpochTime`: a Unix epoch time and the elapsed
/// realtime it was true at. Added in Android 14.
///
/// Matches `UnixEpochTime.writeToParcel`, unchanged from Android 14 through
/// 16: the elapsed realtime, then the Unix epoch time, each an `int64` of
/// milliseconds.
public struct UnixEpochTime: BinderParcelable, Hashable, Sendable {

    public var elapsedRealtimeMillis: Int64
    public var unixEpochTimeMillis: Int64

    public init(elapsedRealtimeMillis: Int64, unixEpochTimeMillis: Int64) {
        self.elapsedRealtimeMillis = elapsedRealtimeMillis
        self.unixEpochTimeMillis = unixEpochTimeMillis
    }

    public init(from reader: inout Parcel.Reader) throws {
        elapsedRealtimeMillis = try reader.readInt64()
        unixEpochTimeMillis = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(elapsedRealtimeMillis)
        parcel.append(unixEpochTimeMillis)
    }
}
