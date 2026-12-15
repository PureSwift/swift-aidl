import Binder

/// `android.app.Notification`: a notification, as an app posts it and a
/// listener receives it.
///
/// Matches `Notification.writeToParcel` for ``AndroidRelease/current``;
/// Android 12 added the foreground service behavior. Most of what the user
/// sees is in ``extras``, such as `android.title` and `android.text`.
///
/// Notifications in the system's own templates have none of the four
/// ``RemoteViews``. Custom layouts have no length to skip them by, so one that
/// cannot be read, such as one with an action Java does not have, makes the whole
/// notification unreadable.
public struct Notification: BinderParcelable, Equatable, Sendable {

    /// The sender's token for running its intents from the background.
    /// `nil` lets the receiver use its own.
    public var allowlistToken: BinderToken?

    /// The time shown, in milliseconds since 1970.
    public var when: Int64 = 0

    public var creationTime: Int64 = 0

    public var smallIcon: Icon?

    public var number: Int32 = 0

    /// Sent when the user taps the notification.
    public var contentIntent: PendingIntent?

    /// Sent when the user dismisses the notification.
    public var deleteIntent: PendingIntent?

    /// Read aloud by accessibility services.
    public var tickerText: CharSequence?

    /// No longer shown.
    public var tickerView: RemoteViews?

    /// The app's own layout, in place of the system's template.
    public var contentView: RemoteViews?

    public var largeIcon: Icon?

    /// `DEFAULT_*` bits.
    public var defaults: Int32 = 0

    /// `FLAG_*` bits, such as `FLAG_AUTO_CANCEL` (`0x10`).
    public var flags: Int32 = 0

    public var sound: Uri?

    /// `-1`, `STREAM_DEFAULT`, by default.
    public var audioStreamType: Int32 = -1

    public var audioAttributes: AudioAttributes?

    public var vibrate: [Int64]?

    public var ledARGB: Int32 = 0
    public var ledOnMS: Int32 = 0
    public var ledOffMS: Int32 = 0
    public var iconLevel: Int32 = 0
    public var fullScreenIntent: PendingIntent?

    /// `PRIORITY_*`, from `-2` to `2`. Channels replaced it.
    public var priority: Int32 = 0

    /// `CATEGORY_*`, such as `msg`.
    public var category: String?

    public var groupKey: String?
    public var sortKey: String?

    /// The notification's content, by `EXTRA_*` key. `nil` when it was null
    /// or could not be decoded; see ``undecodedExtras``.
    public var extras: Bundle? = Bundle()

    /// The entries of extras that ``Bundle`` cannot read, such as ones nested
    /// more than ``ParcelNestingError/limit`` deep, as their bytes. Written
    /// back unchanged while ``extras`` is `nil`, without any binders they
    /// contain.
    public var undecodedExtras: [UInt8]?

    public var actions: [Action]?

    /// The app's own layout for the expanded notification.
    public var bigContentView: RemoteViews?

    /// The app's own layout for the notification shown over other apps.
    public var headsUpContentView: RemoteViews?

    /// `VISIBILITY_*`: `0` private, `1` public, `-1` secret.
    public var visibility: Int32 = 0

    /// Shown instead of this one on a locked device.
    public var publicVersion: Notification? {
        get { publicVersions.first }
        set { publicVersions = newValue.map { [$0] } ?? [] }
    }

    /// An array, since a struct cannot contain itself.
    private var publicVersions: [Notification] = []

    /// ARGB, `0` for the default.
    public var color: Int32 = 0

    public var channelId: String?

    /// Milliseconds after which the system cancels the notification, `0` for
    /// never.
    public var timeoutAfter: Int64 = 0

    public var shortcutId: String?
    public var locusId: LocusId?

    /// `BADGE_ICON_*`.
    public var badgeIcon: Int32 = 0

    public var settingsText: CharSequence?

    /// `GROUP_ALERT_*`.
    public var groupAlertBehavior: Int32 = 0

    public var bubbleMetadata: BubbleMetadata?

    public var allowSystemGeneratedContextualActions = true

    /// `FOREGROUND_SERVICE_*`: whether the system may delay showing a
    /// foreground service's notification. Android 12 added it.
    public var foregroundServiceBehavior: Int32 = 0

    /// Every intent in the notification, which the system allows to run from
    /// the background when it is sent.
    ///
    /// When `nil`, the intents in the other properties are written. Those
    /// inside ``extras`` are not found, so list them all here if it has any.
    public var allPendingIntents: [PendingIntent]?

    public init(channelId: String? = nil, smallIcon: Icon? = nil) {
        self.channelId = channelId
        self.smallIcon = smallIcon
    }

    public init(from reader: inout Parcel.Reader) throws {
        self = try Nesting.deeper(&reader) { try Self(contentsFrom: &$0) }
    }

    private init(contentsFrom reader: inout Parcel.Reader) throws {
        // In parts, so that nested public versions take little stack.
        self.init()
        try readStart(from: &reader)
        publicVersions = try reader.readInt32() != 0 ? [try Notification(from: &reader)] : []
        try readEnd(from: &reader)
    }

    /// The fields before the public version.
    @inline(never)
    private mutating func readStart(from reader: inout Parcel.Reader) throws {
        _ = try reader.readInt32()  // the version, which Java ignores
        allowlistToken = try reader.readToken()
        when = try reader.readInt64()
        creationTime = try reader.readInt64()
        smallIcon = try reader.readPresent(Icon.self)
        number = try reader.readInt32()
        contentIntent = try reader.readPresent(PendingIntent.self)
        deleteIntent = try reader.readPresent(PendingIntent.self)
        if try reader.readInt32() != 0 { tickerText = try reader.readCharSequence() }
        tickerView = try reader.readPresent(RemoteViews.self)
        contentView = try reader.readPresent(RemoteViews.self)
        largeIcon = try reader.readPresent(Icon.self)
        defaults = try reader.readInt32()
        flags = try reader.readInt32()
        sound = try reader.readPresent(Uri.self)
        audioStreamType = try reader.readInt32()
        audioAttributes = try reader.readPresent(AudioAttributes.self)
        vibrate = try reader.readInt64Array()
        ledARGB = try reader.readInt32()
        ledOnMS = try reader.readInt32()
        ledOffMS = try reader.readInt32()
        iconLevel = try reader.readInt32()
        fullScreenIntent = try reader.readPresent(PendingIntent.self)
        priority = try reader.readInt32()
        category = try reader.readString8()
        groupKey = try reader.readString8()
        sortKey = try reader.readString8()
        var undecoded = reader
        do {
            extras = try reader.readBundle()
        } catch {
            extras = nil
            undecodedExtras = try Self.readUndecodedBundle(&undecoded)
            reader = undecoded
        }
        actions = try reader.readTypedArray(Action.self)
        bigContentView = try reader.readPresent(RemoteViews.self)
        headsUpContentView = try reader.readPresent(RemoteViews.self)
        visibility = try reader.readInt32()
    }

    /// The fields after the public version.
    @inline(never)
    private mutating func readEnd(from reader: inout Parcel.Reader) throws {
        color = try reader.readInt32()
        if try reader.readInt32() != 0 { channelId = try reader.readString8() }
        timeoutAfter = try reader.readInt64()
        if try reader.readInt32() != 0 { shortcutId = try reader.readString8() }
        locusId = try reader.readPresent(LocusId.self)
        badgeIcon = try reader.readInt32()
        if try reader.readInt32() != 0 { settingsText = try reader.readCharSequence() }
        groupAlertBehavior = try reader.readInt32()
        bubbleMetadata = try reader.readPresent(BubbleMetadata.self)
        allowSystemGeneratedContextualActions = try reader.readBool()
        if AndroidRelease.current >= .android12 { foregroundServiceBehavior = try reader.readInt32() }
        allPendingIntents = try reader.readParcelableList(PendingIntent.self)
    }

    public func write(to parcel: inout Parcel) throws {
        try writeStart(to: &parcel)
        parcel.append(Int32(publicVersions.isEmpty ? 0 : 1))
        for version in publicVersions { try version.write(to: &parcel) }
        try writeEnd(to: &parcel)
    }

    @inline(never)
    private func writeStart(to parcel: inout Parcel) throws {
        parcel.append(Int32(1))
        parcel.appendToken(allowlistToken)
        parcel.append(when)
        parcel.append(creationTime)
        try parcel.appendPresent(smallIcon)
        parcel.append(number)
        try parcel.appendPresent(contentIntent)
        try parcel.appendPresent(deleteIntent)
        try parcel.appendPresentCharSequence(tickerText)
        try parcel.appendPresent(tickerView)
        try parcel.appendPresent(contentView)
        try parcel.appendPresent(largeIcon)
        parcel.append(defaults)
        parcel.append(flags)
        try parcel.appendPresent(sound)
        parcel.append(audioStreamType)
        try parcel.appendPresent(audioAttributes)
        parcel.appendInt64Array(vibrate)
        parcel.append(ledARGB)
        parcel.append(ledOnMS)
        parcel.append(ledOffMS)
        parcel.append(iconLevel)
        try parcel.appendPresent(fullScreenIntent)
        parcel.append(priority)
        parcel.appendString8(category)
        parcel.appendString8(groupKey)
        parcel.appendString8(sortKey)
        if extras == nil, let undecodedExtras {
            parcel.append(Int32(undecodedExtras.count))
            parcel.append(Bundle.magic)
            parcel.appendRaw(undecodedExtras)
        } else {
            try parcel.appendBundle(extras)
        }
        try parcel.appendTypedArray(actions)
        try parcel.appendPresent(bigContentView)
        try parcel.appendPresent(headsUpContentView)
        parcel.append(visibility)
    }

    @inline(never)
    private func writeEnd(to parcel: inout Parcel) throws {
        parcel.append(color)
        parcel.appendPresentString8(channelId)
        parcel.append(timeoutAfter)
        parcel.appendPresentString8(shortcutId)
        try parcel.appendPresent(locusId)
        parcel.append(badgeIcon)
        try parcel.appendPresentCharSequence(settingsText)
        parcel.append(groupAlertBehavior)
        try parcel.appendPresent(bubbleMetadata)
        parcel.append(allowSystemGeneratedContextualActions)
        if AndroidRelease.current >= .android12 { parcel.append(foregroundServiceBehavior) }
        let intents = allPendingIntents ?? containedIntents
        // Java has no set until it finds an intent.
        try parcel.appendParcelableList(allPendingIntents == nil && intents.isEmpty ? nil : intents)
    }

    /// Whether this is the summary of its group: `FLAG_GROUP_SUMMARY`
    /// (`0x200`) in a notification with a group.
    public var isGroupSummary: Bool {
        groupKey != nil && flags & 0x200 != 0
    }

    /// The distinct intents outside ``extras``, in the order they are written.
    private var containedIntents: [PendingIntent] {
        var all = [contentIntent, deleteIntent].compactMap { $0 }
        all += [tickerView, contentView].compactMap { $0 }.flatMap(\.pendingIntents)
        if let fullScreenIntent { all.append(fullScreenIntent) }
        all += (actions ?? []).compactMap(\.intent)
        all += [bigContentView, headsUpContentView].compactMap { $0 }.flatMap(\.pendingIntents)
        if let publicVersion { all += publicVersion.allPendingIntents ?? publicVersion.containedIntents }
        all += [bubbleMetadata?.intent, bubbleMetadata?.deleteIntent].compactMap { $0 }
        var seen = Set<PendingIntent>()
        return all.filter { seen.insert($0).inserted }
    }

    /// The entries of a bundle, which has a length on every release.
    private static func readUndecodedBundle(_ reader: inout Parcel.Reader) throws -> [UInt8] {
        let length = try reader.readInt32()
        guard length > 0, length.isMultiple(of: 4) else { throw ParcelError.invalidLength(length) }
        let magic = try reader.readInt32()
        guard magic == Bundle.magic else { throw ParcelError.invalidLength(magic) }
        return Array(try reader.read(count: Int(length)))
    }
}

extension Parcel {

    /// `1` and the text, or `0`.
    mutating func appendPresentCharSequence(_ text: CharSequence?) throws {
        append(Int32(text == nil ? 0 : 1))
        if let text { try appendCharSequence(text) }
    }
}
