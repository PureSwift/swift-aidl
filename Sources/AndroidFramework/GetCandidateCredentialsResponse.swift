import Binder

/// `android.credentials.GetCandidateCredentialsResponse`: the credentials
/// that autofill can offer.
///
/// Matches `GetCandidateCredentialsResponse.writeToParcel`, unchanged from
/// Android 15, which added it, through 16.
public struct GetCandidateCredentialsResponse: BinderParcelable, Equatable, Sendable {

    /// At least one.
    public var candidateProviderDataList: [CredentialSelection.GetCredentialProviderData]

    /// Opens the credential picker.
    public var intent: Intent?

    /// The provider that the user prefers.
    public var primaryProviderComponentName: ComponentName?

    public init(
        candidateProviderDataList: [CredentialSelection.GetCredentialProviderData], intent: Intent?,
        primaryProviderComponentName: ComponentName? = nil
    ) {
        self.candidateProviderDataList = candidateProviderDataList
        self.intent = intent
        self.primaryProviderComponentName = primaryProviderComponentName
    }

    public init(from reader: inout Parcel.Reader) throws {
        candidateProviderDataList = try reader.readTypedArray(CredentialSelection.GetCredentialProviderData.self) ?? []
        intent = try reader.readPresent(Intent.self)
        primaryProviderComponentName = try reader.readPresent(ComponentName.self)
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendTypedArray(candidateProviderDataList)
        try parcel.appendPresent(intent)
        try parcel.appendPresent(primaryProviderComponentName)
    }
}
