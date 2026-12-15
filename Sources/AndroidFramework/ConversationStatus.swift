import Binder

/// `android.app.people.ConversationStatus`: what someone in a conversation is
/// doing. Added in Android 12.
///
/// Matches `ConversationStatus.writeToParcel`, unchanged from Android 12
/// through 16: the id as a string, the activity and availability as `int32`s,
/// the description as a `CharSequence` (plain text only), the icon as
/// `writeParcelable` writes an ``Icon``, then the start and end times as
/// `int64`s.
public struct ConversationStatus: BinderParcelable, Equatable, Sendable {

    public var id: String?

    /// `ConversationStatus.ACTIVITY_*`, such as `ACTIVITY_BIRTHDAY` (`1`).
    public var activity: Int32

    /// `AVAILABILITY_*`, such as `AVAILABILITY_AVAILABLE` (`0`); `-1` is
    /// unknown.
    public var availability: Int32
    public var description: String?
    public var icon: Icon?

    /// Milliseconds since the Unix epoch, or `-1` if not set.
    public var startTimeMillis: Int64
    public var endTimeMillis: Int64

    public init(
        id: String?, activity: Int32, availability: Int32 = -1, description: String? = nil, icon: Icon? = nil,
        startTimeMillis: Int64 = -1, endTimeMillis: Int64 = -1
    ) {
        self.id = id
        self.activity = activity
        self.availability = availability
        self.description = description
        self.icon = icon
        self.startTimeMillis = startTimeMillis
        self.endTimeMillis = endTimeMillis
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readString()
        activity = try reader.readInt32()
        availability = try reader.readInt32()
        description = try reader.readCharSequence()
        icon = try reader.readParcelable(Icon.self)
        startTimeMillis = try reader.readInt64()
        endTimeMillis = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(id)
        parcel.append(activity)
        parcel.append(availability)
        parcel.appendCharSequence(description)
        try parcel.appendParcelable(icon)
        parcel.append(startTimeMillis)
        parcel.append(endTimeMillis)
    }
}
