import Binder

/// `android.service.notification.NotificationStats`: what the user did with
/// a notification before it was removed.
///
/// Matches `NotificationStats.writeToParcel` for ``AndroidRelease/current``;
/// Android 16 added whether a smart reply was sent. (The field is in Android
/// 15's source behind a flag that release shipped turned off. Its second
/// quarterly update turned the flag on.)
public struct NotificationStats: BinderParcelable, Hashable, Sendable {

    public var isSeen = false
    public var isExpanded = false
    public var hasDirectReplied = false

    /// Android 16 added it.
    public var hasSmartReplied = false

    public var isSnoozed = false
    public var hasViewedSettings = false
    public var hasInteracted = false

    /// `DISMISSAL_*`, where the user dismissed it, such as `3` for the shade;
    /// `-1` when not dismissed.
    public var dismissalSurface: Int32 = -1

    /// `DISMISS_SENTIMENT_*`: `0` negative, `1` neutral, `2` positive, `-1000`
    /// unknown.
    public var dismissalSentiment: Int32 = -1000

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        isSeen = try reader.readByte() != 0
        isExpanded = try reader.readByte() != 0
        hasDirectReplied = try reader.readByte() != 0
        if AndroidRelease.current >= .android16 { hasSmartReplied = try reader.readByte() != 0 }
        isSnoozed = try reader.readByte() != 0
        hasViewedSettings = try reader.readByte() != 0
        hasInteracted = try reader.readByte() != 0
        dismissalSurface = try reader.readInt32()
        dismissalSentiment = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(byte: isSeen ? 1 : 0)
        parcel.append(byte: isExpanded ? 1 : 0)
        parcel.append(byte: hasDirectReplied ? 1 : 0)
        if AndroidRelease.current >= .android16 { parcel.append(byte: hasSmartReplied ? 1 : 0) }
        parcel.append(byte: isSnoozed ? 1 : 0)
        parcel.append(byte: hasViewedSettings ? 1 : 0)
        parcel.append(byte: hasInteracted ? 1 : 0)
        parcel.append(dismissalSurface)
        parcel.append(dismissalSentiment)
    }
}
