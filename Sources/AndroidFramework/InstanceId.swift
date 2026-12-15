import Binder

/// `com.android.internal.logging.InstanceId`: an id that ties log entries
/// about one thing together.
///
/// Matches `InstanceId.writeToParcel`, unchanged from Android 11 through 16:
/// the id as an `int32`.
public struct InstanceId: BinderParcelable, Hashable, Sendable {

    public var id: Int32

    public init(id: Int32) {
        self.id = id
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
    }
}
