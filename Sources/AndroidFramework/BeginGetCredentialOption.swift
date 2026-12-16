import Binder

/// `android.service.credentials.BeginGetCredentialOption`: a kind of
/// credential that the app accepts.
///
/// Matches `BeginGetCredentialOption.writeToParcel`, unchanged from Android
/// 14, which added it, through 16.
public struct BeginGetCredentialOption: BinderParcelable, Equatable, Sendable {

    /// Such as `"android.credentials.TYPE_PASSWORD_CREDENTIAL"`. Java does
    /// not allow nil.
    public var type: String?

    /// What to look for, such as a passkey request.
    public var candidateQueryData: Bundle

    /// Names the option in the provider's answer. Java does not allow nil.
    public var id: String?

    public init(id: String?, type: String?, candidateQueryData: Bundle = Bundle()) {
        self.type = type
        self.candidateQueryData = candidateQueryData
        self.id = id
    }

    public init(from reader: inout Parcel.Reader) throws {
        type = try reader.readString8()
        candidateQueryData = try reader.readRequiredBundle()
        id = try reader.readString8()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(type)
        try parcel.appendBundle(candidateQueryData)
        parcel.appendString8(id)
    }
}
