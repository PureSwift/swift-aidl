import Binder

/// `android.credentials.CredentialDescription`: credentials that a provider
/// has, for the system to match with requests by itself.
///
/// Matches `CredentialDescription.writeToParcel`, unchanged from Android 14,
/// which added it, through 16.
public struct CredentialDescription: BinderParcelable, Equatable, Sendable {

    /// Such as `"android.credentials.TYPE_PASSWORD_CREDENTIAL"`. Java does
    /// not allow nil.
    public var type: String?

    /// What a request must ask for to match. Java keeps a set, in no
    /// particular order; these are written in the order given.
    public var supportedElementKeys: [String]

    /// At most 16, each of the same type.
    public var credentialEntries: [CredentialEntry]

    public init(type: String?, supportedElementKeys: [String], credentialEntries: [CredentialEntry]) {
        self.type = type
        self.supportedElementKeys = supportedElementKeys
        self.credentialEntries = credentialEntries
    }

    public init(from reader: inout Parcel.Reader) throws {
        type = try reader.readString8()
        supportedElementKeys = try reader.readStringArray()?.compactMap { $0 } ?? []
        credentialEntries = try reader.readTypedArray(CredentialEntry.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(type)
        parcel.appendStringArray(supportedElementKeys)
        try parcel.appendTypedArray(credentialEntries)
    }
}
