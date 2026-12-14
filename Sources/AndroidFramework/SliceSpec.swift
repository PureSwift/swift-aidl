import Binder

/// `android.app.slice.SliceSpec`: a kind of slice and the revision of it an
/// app supports.
///
/// Matches `SliceSpec.writeToParcel`, unchanged from Android 11 through 16:
/// the type as a string, then the revision as an `int32`.
public struct SliceSpec: BinderParcelable, Hashable, Sendable {

    public var type: String?
    public var revision: Int32

    public init(type: String?, revision: Int32) {
        self.type = type
        self.revision = revision
    }

    public init(from reader: inout Parcel.Reader) throws {
        type = try reader.readString()
        revision = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(type)
        parcel.append(revision)
    }
}
