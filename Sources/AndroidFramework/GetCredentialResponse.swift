import Binder

/// `android.credentials.GetCredentialResponse`: the credential the user
/// picked. Added in Android 14.
///
/// Matches `GetCredentialResponse.writeToParcel`, unchanged from Android 14
/// through 16: the credential with `writeTypedObject`.
public struct GetCredentialResponse: BinderParcelable, Equatable, Sendable {

    /// Java does not allow nil.
    public var credential: Credential?

    public init(credential: Credential?) {
        self.credential = credential
    }

    public init(from reader: inout Parcel.Reader) throws {
        credential = try reader.readPresent(Credential.self)
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(credential)
    }
}
