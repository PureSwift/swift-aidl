import Binder

/// `com.android.ims.internal.uce.presence.PresResInstanceInfo`: one device of
/// a contact in a presence list.
///
/// Matches `PresResInstanceInfo.writeToParcel`, unchanged from Android 11
/// through 16: two strings, the state as an `int32`, a string, then the
/// features with `writeParcelableArray`.
public struct PresResInstanceInfo: BinderParcelable, Hashable, Sendable {

    public var id: String?
    public var reason: String?

    /// `UCE_PRES_RES_INSTANCE_STATE_*`, such as
    /// `UCE_PRES_RES_INSTANCE_STATE_ACTIVE` (`0`).
    public var state: Int32

    /// Whose presence it is.
    public var presentityUri: String?

    /// A null array is read as empty, as in Java.
    public var tuples: [PresTupleInfo]

    public init(
        id: String?, reason: String? = "", state: Int32 = 0, presentityUri: String? = "",
        tuples: [PresTupleInfo] = []
    ) {
        self.id = id
        self.reason = reason
        self.state = state
        self.presentityUri = presentityUri
        self.tuples = tuples
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readString()
        reason = try reader.readString()
        state = try reader.readInt32()
        presentityUri = try reader.readString()
        tuples = try reader.readParcelableArray(PresTupleInfo.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(id)
        parcel.appendOptionalString(reason)
        parcel.append(state)
        parcel.appendOptionalString(presentityUri)
        try parcel.appendParcelableArray(tuples)
    }
}
