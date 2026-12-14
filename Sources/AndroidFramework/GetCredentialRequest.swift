import Binder

/// `android.credentials.GetCredentialRequest`: a request to the credential
/// manager for a credential, such as a password or passkey. Added in
/// Android 14.
///
/// Matches `GetCredentialRequest.writeToParcel`, unchanged from Android 14
/// through 16: the options as a typed list of ``CredentialOption``, the
/// data as a ``Bundle``, whether to always send app info to the provider as
/// an `int32`, then the origin as a `String8`.
public struct GetCredentialRequest: BinderParcelable, Equatable, Sendable {

    public var credentialOptions: [CredentialOption]
    public var data: Bundle
    public var alwaysSendAppInfoToProvider: Bool

    /// The origin of a privileged caller, such as a browser, calling on
    /// behalf of a website.
    public var origin: String?

    public init(
        credentialOptions: [CredentialOption], data: Bundle = Bundle(), alwaysSendAppInfoToProvider: Bool = true,
        origin: String? = nil
    ) {
        self.credentialOptions = credentialOptions
        self.data = data
        self.alwaysSendAppInfoToProvider = alwaysSendAppInfoToProvider
        self.origin = origin
    }

    public init(from reader: inout Parcel.Reader) throws {
        credentialOptions = try reader.readTypedArray(CredentialOption.self) ?? []
        guard let data = try reader.readBundle() else { throw ParcelError.invalidLength(-1) }
        self.data = data
        alwaysSendAppInfoToProvider = try reader.readBool()
        origin = try reader.readString8()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendTypedArray(credentialOptions)
        try parcel.appendBundle(data)
        parcel.append(alwaysSendAppInfoToProvider)
        parcel.appendString8(origin)
    }
}

/// `android.credentials.CredentialOption`: one kind of credential a
/// ``GetCredentialRequest`` asks for. Added in Android 14.
///
/// Matches `CredentialOption.writeToParcel`, unchanged from Android 14
/// through 16: the type as a `String8`, the retrieval data and candidate
/// query data as ``Bundle``s, whether a system provider is required as an
/// `int32`, then the allowed providers with `writeArraySet`: a count, then
/// each as `writeValue` writes a ``ComponentName``.
public struct CredentialOption: BinderParcelable, Equatable, Sendable {

    /// Such as `"android.credentials.TYPE_PASSWORD_CREDENTIAL"`.
    public var type: String?
    public var credentialRetrievalData: Bundle
    public var candidateQueryData: Bundle
    public var isSystemProviderRequired: Bool

    /// The providers allowed to answer; empty for any. Java writes an
    /// `ArraySet`, in hash order; these are written in the order given.
    public var allowedProviders: [ComponentName]

    public init(
        type: String?, credentialRetrievalData: Bundle = Bundle(), candidateQueryData: Bundle = Bundle(),
        isSystemProviderRequired: Bool = false, allowedProviders: [ComponentName] = []
    ) {
        self.type = type
        self.credentialRetrievalData = credentialRetrievalData
        self.candidateQueryData = candidateQueryData
        self.isSystemProviderRequired = isSystemProviderRequired
        self.allowedProviders = allowedProviders
    }

    public init(from reader: inout Parcel.Reader) throws {
        type = try reader.readString8()
        guard let credentialRetrievalData = try reader.readBundle(), let candidateQueryData = try reader.readBundle()
        else { throw ParcelError.invalidLength(-1) }
        self.credentialRetrievalData = credentialRetrievalData
        self.candidateQueryData = candidateQueryData
        isSystemProviderRequired = try reader.readBool()
        guard let allowedProviders = try reader.readParcelableList(ComponentName.self) else {
            throw ParcelError.invalidLength(-1)
        }
        self.allowedProviders = allowedProviders
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(type)
        try parcel.appendBundle(credentialRetrievalData)
        try parcel.appendBundle(candidateQueryData)
        parcel.append(isSystemProviderRequired)
        try parcel.appendParcelableList(allowedProviders)
    }
}
