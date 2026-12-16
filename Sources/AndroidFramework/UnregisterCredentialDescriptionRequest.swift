import Binder

/// `android.credentials.UnregisterCredentialDescriptionRequest`: takes back
/// what a ``RegisterCredentialDescriptionRequest`` told the system.
///
/// Matches `UnregisterCredentialDescriptionRequest.writeToParcel`, unchanged
/// from Android 14, which added it, through 16.
public struct UnregisterCredentialDescriptionRequest: BinderParcelable, Equatable, Sendable {

    public var credentialDescriptions: [CredentialDescription]

    public init(credentialDescriptions: [CredentialDescription]) {
        self.credentialDescriptions = credentialDescriptions
    }

    public init(from reader: inout Parcel.Reader) throws {
        credentialDescriptions = try reader.readTypedArray(CredentialDescription.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendTypedArray(credentialDescriptions)
    }
}
