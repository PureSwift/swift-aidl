import Binder

/// `android.service.voice.VisualQueryDetectionServiceFailure`: why a visual
/// query detection service failed. Added in Android 14.
///
/// Matches `VisualQueryDetectionServiceFailure.writeToParcel`, unchanged from
/// Android 14 through 16: the error code as an `int32`, then the message as a
/// UTF-8 `String8`.
public struct VisualQueryDetectionServiceFailure: BinderParcelable, Hashable, Sendable {

    /// `ERROR_CODE_*`, such as `ERROR_CODE_REMOTE_EXCEPTION` (`5`).
    public var errorCode: Int32
    public var errorMessage: String?

    public init(errorCode: Int32, errorMessage: String?) {
        self.errorCode = errorCode
        self.errorMessage = errorMessage
    }

    public init(from reader: inout Parcel.Reader) throws {
        errorCode = try reader.readInt32()
        errorMessage = try reader.readString8()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(errorCode)
        parcel.appendString8(errorMessage)
    }
}
