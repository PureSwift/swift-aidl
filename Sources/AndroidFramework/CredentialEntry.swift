import Binder

/// `android.service.credentials.CredentialEntry`: a credential for the user
/// to pick.
///
/// Matches `CredentialEntry.writeToParcel`, unchanged from Android 14, which
/// added it, through 16.
public struct CredentialEntry: BinderParcelable, Equatable, Sendable {

    /// Such as `"android.credentials.TYPE_PASSWORD_CREDENTIAL"`. Java does
    /// not allow nil.
    public var type: String?

    /// What to show, and the intent to send once picked, as the
    /// `androidx.credentials` library makes it. Java does not allow nil.
    public var slice: Slice?

    /// The option of the request that this answers.
    public var beginGetCredentialOptionId: String?

    public init(type: String?, slice: Slice?, beginGetCredentialOptionId: String? = nil) {
        self.type = type
        self.slice = slice
        self.beginGetCredentialOptionId = beginGetCredentialOptionId
    }

    public init(from reader: inout Parcel.Reader) throws {
        type = try reader.readString8()
        slice = try reader.readPresent(Slice.self)
        beginGetCredentialOptionId = try reader.readString8()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(type)
        try parcel.appendPresent(slice)
        parcel.appendString8(beginGetCredentialOptionId)
    }
}
