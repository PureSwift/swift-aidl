import Binder

/// `android.app.search.SearchSessionId`: identifies a search session with
/// the system's search service.
///
/// Matches `SearchSessionId.writeToParcel`: the ID as a `String16`, then the
/// user ID.
public struct SearchSessionId: BinderParcelable, Hashable, Sendable {

    public var id: String
    public var userId: Int32

    public init(id: String, userId: Int32) {
        self.id = id
        self.userId = userId
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let id = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.init(id: id, userId: try reader.readInt32())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        parcel.append(userId)
    }
}
