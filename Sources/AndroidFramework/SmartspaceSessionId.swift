import Binder

/// `android.app.smartspace.SmartspaceSessionId`: identifies a session with
/// the system's smartspace service.
///
/// Matches `SmartspaceSessionId.writeToParcel`: the ID as a `String16`, then
/// the user as a typed `UserHandle`, behind a presence marker.
public struct SmartspaceSessionId: BinderParcelable, Hashable, Sendable {

    public var id: String?
    public var userHandle: UserHandle?

    public init(id: String?, userHandle: UserHandle?) {
        self.id = id
        self.userHandle = userHandle
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(id: try reader.readString(), userHandle: try reader.readPresent(UserHandle.self))
    }

    public func write(to parcel: inout Parcel) throws {
        if let id { parcel.append(id) } else { parcel.appendNullString() }
        try parcel.appendPresent(userHandle)
    }
}
