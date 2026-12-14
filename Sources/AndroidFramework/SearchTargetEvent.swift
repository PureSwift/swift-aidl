import Binder

/// `android.app.search.SearchTargetEvent`: what the user did with search
/// results. Added in Android 12.
///
/// Matches `SearchTargetEvent.writeToParcel`, unchanged from Android 12
/// through 16: the target ids with `writeStringList`, the location as a
/// string, then the action and flags as `int32`s.
public struct SearchTargetEvent: BinderParcelable, Hashable, Sendable {

    public var targetIds: [String?]?
    public var location: String?

    /// `SearchTargetEvent.ACTION_*`, such as `ACTION_TAP` (`3`).
    public var action: Int32

    /// `SearchTargetEvent.FLAG_*` bits, such as `FLAG_IME_SHOWN` (`1`).
    public var flags: Int32

    public init(targetIds: [String?]?, location: String? = nil, action: Int32, flags: Int32 = 0) {
        self.targetIds = targetIds
        self.location = location
        self.action = action
        self.flags = flags
    }

    public init(from reader: inout Parcel.Reader) throws {
        targetIds = try reader.readStringArray()
        location = try reader.readString()
        action = try reader.readInt32()
        flags = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStringArray(targetIds)
        parcel.appendOptionalString(location)
        parcel.append(action)
        parcel.append(flags)
    }
}
