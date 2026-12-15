import Binder

/// `android.app.people.ConversationChannel`: a conversation, with its shortcut
/// and notification settings. Added in Android 12.
///
/// Matches `ConversationChannel.writeToParcel`, unchanged from Android 12
/// through 16: the shortcut as `writeParcelable` writes a ``ShortcutInfo``,
/// the uid as an `int32`, the notification channel and its group likewise, the
/// last event as an `int64`, two flags as `int32`s, then the statuses with
/// `writeParcelableList`.
public struct ConversationChannel: BinderParcelable, Equatable, Sendable {

    public var shortcutInfo: ShortcutInfo?

    /// The app's uid.
    public var uid: Int32
    public var notificationChannel: NotificationChannel?
    public var notificationChannelGroup: NotificationChannelGroup?

    /// Milliseconds since the Unix epoch.
    public var lastEventTimestamp: Int64
    public var hasActiveNotifications: Bool
    public var hasBirthdayToday: Bool
    public var statuses: [ConversationStatus]

    public init(
        shortcutInfo: ShortcutInfo?, uid: Int32, notificationChannel: NotificationChannel? = nil,
        notificationChannelGroup: NotificationChannelGroup? = nil, lastEventTimestamp: Int64 = 0,
        hasActiveNotifications: Bool = false, hasBirthdayToday: Bool = false, statuses: [ConversationStatus] = []
    ) {
        self.shortcutInfo = shortcutInfo
        self.uid = uid
        self.notificationChannel = notificationChannel
        self.notificationChannelGroup = notificationChannelGroup
        self.lastEventTimestamp = lastEventTimestamp
        self.hasActiveNotifications = hasActiveNotifications
        self.hasBirthdayToday = hasBirthdayToday
        self.statuses = statuses
    }

    public init(from reader: inout Parcel.Reader) throws {
        shortcutInfo = try reader.readParcelable(ShortcutInfo.self)
        uid = try reader.readInt32()
        notificationChannel = try reader.readParcelable(NotificationChannel.self)
        notificationChannelGroup = try reader.readParcelable(NotificationChannelGroup.self)
        lastEventTimestamp = try reader.readInt64()
        hasActiveNotifications = try reader.readBool()
        hasBirthdayToday = try reader.readBool()
        statuses = try reader.readParcelableArray(ConversationStatus.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(shortcutInfo)
        parcel.append(uid)
        try parcel.appendParcelable(notificationChannel)
        try parcel.appendParcelable(notificationChannelGroup)
        parcel.append(lastEventTimestamp)
        parcel.append(hasActiveNotifications)
        parcel.append(hasBirthdayToday)
        // `writeParcelableList` writes the same as `writeParcelableArray`.
        try parcel.appendParcelableArray(statuses)
    }
}
