import Binder

/// `android.content.LocusId`: an app-defined ID tying together state across
/// shortcuts, notifications and activities.
///
/// Matches `LocusId.writeToParcel`: the ID as a `String16`.
public struct LocusId: BinderParcelable, Hashable, Sendable {

    public var id: String

    public init(_ id: String) {
        self.id = id
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let id = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.id = id
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
    }
}
