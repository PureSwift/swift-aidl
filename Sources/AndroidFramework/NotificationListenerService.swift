import Binder

/// A namespace for types nested in
/// `android.service.notification.NotificationListenerService`.
public enum NotificationListenerService {}

extension NotificationListenerService {

    /// `NotificationListenerService.Ranking`: where a notification ranks, and
    /// what the system and the notification assistant decided about it.
    ///
    /// Matches `Ranking.writeToParcel` for ``AndroidRelease/current``:
    ///
    /// | Android | Adds |
    /// |---|---|
    /// | 12 | ranking score, ranking adjustment |
    /// | 14 | proposed importance, sensitive content flag |
    /// | 16 | summarization |
    public struct Ranking: BinderParcelable, Equatable, Sendable {

        /// The ``StatusBarNotification/key`` of the notification.
        public var key: String?

        /// The position in the list, from `0`.
        public var rank: Int32 = 0
        public var isAmbient = false

        /// Whether it may interrupt the user under Do Not Disturb.
        public var matchesInterruptionFilter = false

        /// The user's choice of lock screen visibility, `-1000` for none.
        public var visibilityOverride: Int32 = -1000
        public var suppressedVisualEffects: Int32 = 0

        /// `IMPORTANCE_*`.
        public var importance: Int32 = 0

        /// Styled text cannot be read.
        public var importanceExplanation: String?

        /// Android 12 added it.
        public var rankingScore: Float = 0
        public var overrideGroupKey: String?
        public var channel: NotificationChannel?
        public var overridePeople: [String?]?
        public var snoozeCriteria: [SnoozeCriterion]?
        public var showBadge = false

        /// `USER_SENTIMENT_*`: `-1` negative, `0` neutral, `1` positive.
        public var userSentiment: Int32 = 0

        /// Whether the posting app is suspended, which hides the notification.
        public var isSuspended = false

        /// Milliseconds since 1970.
        public var lastAudiblyAlerted: Int64 = 0
        public var isNoisy = false

        /// Actions the notification assistant suggests.
        public var smartActions: [Notification.Action]?

        /// Replies the notification assistant suggests. Styled text cannot be
        /// read.
        public var smartReplies: [String?]?
        public var canBubble = false

        /// Whether an update changed the text. Android 11 and 12 call it visually
        /// interruptive.
        public var isTextChanged = false
        public var isConversation = false

        /// The conversation's shortcut.
        public var shortcutInfo: ShortcutInfo?

        /// `RANKING_*`: whether the assistant promoted (`1`) or demoted (`-1`)
        /// it. Android 12 added it.
        public var rankingAdjustment: Int32 = 0
        public var isBubble = false

        /// Android 14 added it.
        public var proposedImportance: Int32 = 0

        /// Android 14 added it.
        public var hasSensitiveContent = false

        /// A generated summary. Android 16 added it.
        public var summarization: String?

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            let version = try reader.readInt32()
            guard version == Self.version else { throw ParcelError.invalidLength(version) }
            key = try reader.readString()
            rank = try reader.readInt32()
            isAmbient = try reader.readBool()
            matchesInterruptionFilter = try reader.readBool()
            visibilityOverride = try reader.readInt32()
            suppressedVisualEffects = try reader.readInt32()
            importance = try reader.readInt32()
            importanceExplanation = try reader.readCharSequence()
            if AndroidRelease.current >= .android12 { rankingScore = try reader.readFloat() }
            overrideGroupKey = try reader.readString()
            channel = try reader.readParcelable(NotificationChannel.self)
            overridePeople = try reader.readStringArray()
            snoozeCriteria = try reader.readTypedArray(SnoozeCriterion.self)
            showBadge = try reader.readBool()
            userSentiment = try reader.readInt32()
            isSuspended = try reader.readBool()
            lastAudiblyAlerted = try reader.readInt64()
            isNoisy = try reader.readBool()
            smartActions = try reader.readTypedArray(Notification.Action.self)
            smartReplies = try reader.readArray { try $0.readCharSequence() }
            canBubble = try reader.readBool()
            isTextChanged = try reader.readBool()
            isConversation = try reader.readBool()
            shortcutInfo = try reader.readParcelable(ShortcutInfo.self)
            if AndroidRelease.current >= .android12 { rankingAdjustment = try reader.readInt32() }
            isBubble = try reader.readBool()
            if AndroidRelease.current >= .android14 {
                proposedImportance = try reader.readInt32()
                hasSensitiveContent = try reader.readBool()
            }
            if AndroidRelease.current >= .android16 { summarization = try reader.readString() }
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(Self.version)
            parcel.appendOptionalString(key)
            parcel.append(rank)
            parcel.append(isAmbient)
            parcel.append(matchesInterruptionFilter)
            parcel.append(visibilityOverride)
            parcel.append(suppressedVisualEffects)
            parcel.append(importance)
            parcel.appendCharSequence(importanceExplanation)
            if AndroidRelease.current >= .android12 { parcel.appendFloat(rankingScore) }
            parcel.appendOptionalString(overrideGroupKey)
            try parcel.appendParcelable(channel)
            parcel.appendStringArray(overridePeople)
            try parcel.appendTypedArray(snoozeCriteria)
            parcel.append(showBadge)
            parcel.append(userSentiment)
            parcel.append(isSuspended)
            parcel.append(lastAudiblyAlerted)
            parcel.append(isNoisy)
            try parcel.appendTypedArray(smartActions)
            parcel.appendCharSequenceArray(smartReplies)
            parcel.append(canBubble)
            parcel.append(isTextChanged)
            parcel.append(isConversation)
            try parcel.appendParcelable(shortcutInfo)
            if AndroidRelease.current >= .android12 { parcel.append(rankingAdjustment) }
            parcel.append(isBubble)
            if AndroidRelease.current >= .android14 {
                parcel.append(proposedImportance)
                parcel.append(hasSensitiveContent)
            }
            if AndroidRelease.current >= .android16 { parcel.appendOptionalString(summarization) }
        }

        /// `PARCEL_VERSION`, which Java requires.
        private static let version: Int32 = 2
    }
}
