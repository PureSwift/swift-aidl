import Binder

/// `android.os.ParcelableException`: an exception to send to another process.
///
/// Matches `ParcelableException.writeToParcel`, unchanged from Android 11
/// through 16: the class name of its cause, then the message, as strings.
/// Java creates the cause from them, or a `RuntimeException` when it can't.
public struct ParcelableException: BinderParcelable, Hashable, Sendable {

    /// Such as `"java.io.IOException"`.
    public var causeClassName: String?
    public var message: String?

    public init(causeClassName: String?, message: String? = nil) {
        self.causeClassName = causeClassName
        self.message = message
    }

    public init(from reader: inout Parcel.Reader) throws {
        causeClassName = try reader.readString()
        message = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(causeClassName)
        parcel.appendOptionalString(message)
    }
}
