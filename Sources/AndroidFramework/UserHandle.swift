import Binder

/// `android.os.UserHandle`: an Android user, by id.
///
/// Matches `UserHandle.writeToParcel`: the user id as an `int32`.
public struct UserHandle: BinderParcelable, Hashable, Sendable {

    /// The user id.
    public var identifier: Int32

    public init(identifier: Int32) {
        self.identifier = identifier
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.identifier = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(identifier)
    }
}

public extension UserHandle {

    /// The system user, `UserHandle.SYSTEM`.
    static let system = UserHandle(identifier: 0)

    /// All users, `UserHandle.ALL`.
    static let all = UserHandle(identifier: -1)

    /// The current foreground user, `UserHandle.CURRENT`.
    static let current = UserHandle(identifier: -2)
}
