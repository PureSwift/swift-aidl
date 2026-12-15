import Binder

/// `android.credentials.Credential`: a credential, such as a password or a
/// passkey. Added in Android 14.
///
/// Matches `Credential.writeToParcel`, unchanged from Android 14 through 16:
/// the type as a `String8`, then the data as a ``Bundle``.
public struct Credential: BinderParcelable, Equatable, Sendable {

    /// Such as `"android.credentials.TYPE_PASSWORD_CREDENTIAL"`.
    public var type: String?

    /// What it holds depends on the type. Java does not allow nil.
    public var data: Bundle?

    public init(type: String?, data: Bundle?) {
        self.type = type
        self.data = data
    }

    public init(from reader: inout Parcel.Reader) throws {
        type = try reader.readString8()
        data = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(type)
        try parcel.appendBundle(data)
    }
}
