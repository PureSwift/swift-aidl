import Binder

/// `android.app.RemoteLockscreenValidationResult`: how checking a guess of
/// another device's lock screen went. Added in Android 14.
///
/// Matches `RemoteLockscreenValidationResult.writeToParcel`, unchanged from
/// Android 14 through 16: the result code as an `int32`, then the timeout as
/// an `int64`.
public struct RemoteLockscreenValidationResult: BinderParcelable, Hashable, Sendable {

    /// `RESULT_*`, such as `RESULT_GUESS_VALID` (`1`) or `RESULT_LOCKOUT`
    /// (`3`).
    public var resultCode: Int32

    /// How long to wait before the next guess, for `RESULT_LOCKOUT`.
    public var timeoutMillis: Int64

    public init(resultCode: Int32, timeoutMillis: Int64 = 0) {
        self.resultCode = resultCode
        self.timeoutMillis = timeoutMillis
    }

    public init(from reader: inout Parcel.Reader) throws {
        resultCode = try reader.readInt32()
        timeoutMillis = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(resultCode)
        parcel.append(timeoutMillis)
    }
}
