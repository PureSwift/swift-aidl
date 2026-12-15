import Binder

/// `android.app.prediction.AppTargetId`: the id of an ``AppTarget``.
///
/// Matches `AppTargetId.writeToParcel`, unchanged from Android 11 through 16:
/// the id as a string.
public struct AppTargetId: BinderParcelable, Hashable, Sendable {

    public var id: String?

    public init(id: String?) {
        self.id = id
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(id)
    }
}
