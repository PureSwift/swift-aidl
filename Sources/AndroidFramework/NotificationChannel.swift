import Binder

/// `android.app.NotificationChannel`: a category of notifications an app
/// posts, with the sound, vibration and other settings the user can change.
///
/// Matches `NotificationChannel.writeToParcel` for ``AndroidRelease/current``.
/// The layout changed in these releases:
///
/// | Release | Change |
/// |---|---|
/// | 11 | the base layout; ``importanceLockedByOEM`` after ``allowBubbles`` |
/// | 12 | ``deletedTime`` added at the end |
/// | 13 | ``importanceLockedByOEM`` removed; ``importanceLockedDefaultApp`` added at the end |
/// | 15 | ``vibrationPattern`` moved from after ``lights`` to the end, followed by ``vibrationEffect`` |
///
/// The defaults are Java's, except ``sound`` and ``audioAttributes``, which
/// Java sets to the system's default notification sound and attributes, and
/// which are `nil` here.
public struct NotificationChannel: BinderParcelable, Equatable, Sendable {

    public var id: String?
    public var name: String?
    public var description: String?

    /// `NotificationManager.IMPORTANCE_*`, or `-1000` when unspecified.
    public var importance: Int32 = -1000

    /// Whether notifications can interrupt Do Not Disturb.
    public var bypassDnd = false

    /// `Notification.VISIBILITY_*`, or `-1000` for no override.
    public var lockscreenVisibility: Int32 = -1000

    public var sound: Uri?
    public var lights = false

    /// Off and on durations in milliseconds.
    public var vibrationPattern: [Int64]?

    /// `USER_LOCKED_*` bits for the settings the user has changed.
    public var userLockedFields: Int32 = 0

    /// Whether a foreground service or user-visible job has posted to the
    /// channel; `mFgServiceShown` before Android 14.
    public var userVisibleTaskShown = false

    public var vibrationEnabled = false
    public var showBadge = true
    public var deleted = false
    public var group: String?
    public var audioAttributes: AudioAttributes?

    /// An ARGB color, or `0` for the default.
    public var lightColor: Int32 = 0

    public var blockableSystem = false

    /// `-1` default, `0` never, `1` allowed.
    public var allowBubbles: Int32 = -1

    /// Android 11 and 12 only.
    public var importanceLockedByOEM = false

    public var originalImportance: Int32 = -1000

    /// The ID of the channel a conversation channel belongs to.
    public var parentId: String?

    public var conversationId: String?
    public var demoted = false
    public var importantConversation = false

    /// When the channel was deleted, in milliseconds since 1970. Android 12
    /// and later.
    public var deletedTime: Int64 = 0

    /// Android 13 and later.
    public var importanceLockedDefaultApp = false

    /// Android 15 and later, where the `notification_channel_vibration_effect_api`
    /// flag is on in the release configurations.
    public var vibrationEffect: VibrationEffect?

    public init(id: String?, name: String?, importance: Int32) {
        self.id = id
        self.name = name
        self.importance = importance
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(id: nil, name: nil, importance: 0)
        id = try reader.readByteMarkedString()
        name = try reader.readByteMarkedString()
        description = try reader.readByteMarkedString()
        importance = try reader.readInt32()
        bypassDnd = try reader.readInt32() != 0
        lockscreenVisibility = try reader.readInt32()
        sound = try reader.readInt32() != 0 ? try Uri(from: &reader) : nil
        lights = try reader.readInt32() != 0
        if release < .android15 { vibrationPattern = try reader.readInt64Array() }
        userLockedFields = try reader.readInt32()
        userVisibleTaskShown = try reader.readInt32() != 0
        vibrationEnabled = try reader.readInt32() != 0
        showBadge = try reader.readInt32() != 0
        deleted = try reader.readInt32() != 0
        group = try reader.readByteMarkedString()
        audioAttributes = try reader.readPresent(AudioAttributes.self)
        lightColor = try reader.readInt32()
        blockableSystem = try reader.readBool()
        allowBubbles = try reader.readInt32()
        if release < .android13 { importanceLockedByOEM = try reader.readBool() }
        originalImportance = try reader.readInt32()
        parentId = try reader.readString()
        conversationId = try reader.readString()
        demoted = try reader.readBool()
        importantConversation = try reader.readBool()
        if release >= .android12 { deletedTime = try reader.readInt64() }
        if release >= .android13 { importanceLockedDefaultApp = try reader.readBool() }
        if release >= .android15 {
            vibrationPattern = try reader.readInt64Array()
            vibrationEffect = try reader.readPresent(VibrationEffect.self)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendByteMarkedString(id)
        parcel.appendByteMarkedString(name)
        parcel.appendByteMarkedString(description)
        parcel.append(importance)
        parcel.append(bypassDnd)
        parcel.append(lockscreenVisibility)
        if let sound {
            parcel.append(Int32(1))
            try sound.write(to: &parcel)
        } else {
            parcel.append(Int32(0))
        }
        parcel.append(lights)
        if release < .android15 { parcel.appendInt64Array(vibrationPattern) }
        parcel.append(userLockedFields)
        parcel.append(userVisibleTaskShown)
        parcel.append(vibrationEnabled)
        parcel.append(showBadge)
        parcel.append(deleted)
        parcel.appendByteMarkedString(group)
        try parcel.appendPresent(audioAttributes)
        parcel.append(lightColor)
        parcel.append(blockableSystem)
        parcel.append(allowBubbles)
        if release < .android13 { parcel.append(importanceLockedByOEM) }
        parcel.append(originalImportance)
        parcel.appendOptionalString(parentId)
        parcel.appendOptionalString(conversationId)
        parcel.append(demoted)
        parcel.append(importantConversation)
        if release >= .android12 { parcel.append(deletedTime) }
        if release >= .android13 { parcel.append(importanceLockedDefaultApp) }
        if release >= .android15 {
            parcel.appendInt64Array(vibrationPattern)
            try parcel.appendPresent(vibrationEffect)
        }
    }
}

extension Parcel {

    /// A `1` byte then a `String16`, or a `0` byte for null.
    mutating func appendByteMarkedString(_ string: String?) {
        if let string {
            append(Int32(1))
            append(string)
        } else {
            append(Int32(0))
        }
    }
}

extension Parcel.Reader {

    /// A `1` byte then a `String16`, or `nil` after a `0` byte.
    mutating func readByteMarkedString() throws -> String? {
        try readInt32() != 0 ? try readString() : nil
    }
}
