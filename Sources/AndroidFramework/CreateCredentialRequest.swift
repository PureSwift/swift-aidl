import Binder

/// `android.credentials.CreateCredentialRequest`: asks the user to save a
/// credential, such as a password or a passkey.
///
/// Matches `CreateCredentialRequest.writeToParcel`, unchanged from Android
/// 14, which added it, through 16.
public struct CreateCredentialRequest: BinderParcelable, Equatable, Sendable {

    /// Such as `"android.credentials.TYPE_PASSWORD_CREDENTIAL"`. Java does
    /// not allow nil.
    public var type: String?

    /// All of the credential, for the provider that the user picks.
    public var credentialData: Bundle = Bundle()

    /// What every provider gets to see, which should have no secrets.
    public var candidateQueryData: Bundle = Bundle()

    public var isSystemProviderRequired = false

    /// Also tell the providers who is asking before the user picks one.
    public var alwaysSendAppInfoToProvider = true

    /// The origin of a privileged caller, such as a browser, calling on
    /// behalf of a website.
    public var origin: String?

    public init(
        type: String?, credentialData: Bundle = Bundle(), candidateQueryData: Bundle = Bundle(),
        isSystemProviderRequired: Bool = false, alwaysSendAppInfoToProvider: Bool = true,
        origin: String? = nil
    ) {
        self.type = type
        self.credentialData = credentialData
        self.candidateQueryData = candidateQueryData
        self.isSystemProviderRequired = isSystemProviderRequired
        self.alwaysSendAppInfoToProvider = alwaysSendAppInfoToProvider
        self.origin = origin
    }

    public init(from reader: inout Parcel.Reader) throws {
        type = try reader.readString8()
        credentialData = try reader.readRequiredBundle()
        candidateQueryData = try reader.readRequiredBundle()
        isSystemProviderRequired = try reader.readBool()
        alwaysSendAppInfoToProvider = try reader.readBool()
        origin = try reader.readString8()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(type)
        try parcel.appendBundle(credentialData)
        try parcel.appendBundle(candidateQueryData)
        parcel.append(isSystemProviderRequired)
        parcel.append(alwaysSendAppInfoToProvider)
        parcel.appendString8(origin)
    }
}
