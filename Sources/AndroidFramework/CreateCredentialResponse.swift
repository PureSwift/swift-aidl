import Binder

/// `android.credentials.CreateCredentialResponse`: a credential was created.
///
/// Matches `CreateCredentialResponse.writeToParcel`, unchanged from Android
/// 14, which added it, through 16.
public struct CreateCredentialResponse: BinderParcelable, Equatable, Sendable {

    /// What it holds depends on the type of the credential.
    public var data: Bundle = Bundle()

    public init(data: Bundle = Bundle()) {
        self.data = data
    }

    public init(from reader: inout Parcel.Reader) throws {
        data = try reader.readRequiredBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendBundle(data)
    }
}
