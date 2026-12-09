import Binder

/// `android.app.prediction.AppPredictionSessionId`: identifies an app
/// prediction session.
///
/// Matches `AppPredictionSessionId.writeToParcel`: the id as a `String16`,
/// then the user id as an `int32`.
public struct AppPredictionSessionId: BinderParcelable, Hashable, Sendable {

    /// The session id.
    public var id: String

    /// The user the session belongs to.
    public var userID: Int32

    public init(id: String, userID: Int32) {
        self.id = id
        self.userID = userID
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let id = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.id = id
        self.userID = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        parcel.append(userID)
    }
}
