import Binder

/// `android.accounts.Account`: an account, by name and type.
///
/// Matches `Account.writeToParcel`: the name, the type and the access id, each
/// as a `String16`. Java rejects an empty or null name or type when it reads
/// them, so this does too; the access id may be null.
public struct Account: BinderParcelable, Hashable, Sendable {

    /// The account name, such as an email address.
    public var name: String

    /// The authenticator type, such as `"com.google"`.
    public var type: String

    /// Identifies the account to the account manager when it was granted to an
    /// app, if it was.
    public var accessID: String?

    public init(name: String, type: String, accessID: String? = nil) {
        self.name = name
        self.type = type
        self.accessID = accessID
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let name = try reader.readString(), !name.isEmpty,
              let type = try reader.readString(), !type.isEmpty else {
            throw ParcelError.invalidLength(-1)
        }
        self.name = name
        self.type = type
        self.accessID = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(name)
        parcel.append(type)
        if let accessID {
            parcel.append(accessID)
        } else {
            parcel.appendNullString()
        }
    }
}
