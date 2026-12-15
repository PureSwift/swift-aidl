import Binder

/// `android.service.voice.SoundTriggerFailure`: why sound trigger detection
/// failed. Added in Android 14.
///
/// Matches `SoundTriggerFailure.writeToParcel`, unchanged from Android 14
/// through 16: the error code as an `int32`, then the message as a `String8`.
public struct SoundTriggerFailure: BinderParcelable, Hashable, Sendable {

    /// `ERROR_CODE_*`, such as `ERROR_CODE_MODULE_DIED` (`1`).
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
