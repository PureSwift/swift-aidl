import Binder

/// `android.content.pm.KeySet`: an opaque handle to a set of signing keys,
/// issued by the package manager.
///
/// Matches `KeySet.writeToParcel`: the token binder.
public struct KeySet: BinderParcelable, Sendable {

    public var token: any IBinder

    public init(token: any IBinder) {
        self.token = token
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let token = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
        self.token = token
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStrongBinder(token)
    }
}

extension KeySet: Hashable {

    /// Equal when they hold the same token, as Java's `equals` compares it.
    public static func == (lhs: KeySet, rhs: KeySet) -> Bool {
        lhs.token === rhs.token
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(token))
    }
}
