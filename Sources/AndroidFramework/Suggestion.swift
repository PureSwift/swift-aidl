import Binder

/// `android.service.settings.suggestions.Suggestion`: a suggestion the
/// Settings app shows.
///
/// Matches `Suggestion.writeToParcel`, unchanged from Android 11 through 16:
/// the id as a string, the title and summary as `CharSequence`s, the icon as
/// `writeParcelable` writes an ``Icon``, the flags as an `int32`, then the
/// pending intent as `writeParcelable` writes a ``PendingIntent``.
public struct Suggestion: BinderParcelable, Sendable {

    /// `FLAG_HAS_BUTTON`: show the suggestion with a button.
    public static let flagHasButton: Int32 = 1 << 0

    /// `FLAG_ICON_TINTABLE`: the icon can be tinted.
    public static let flagIconTintable: Int32 = 1 << 1

    public var id: String?
    public var title: CharSequence?
    public var summary: CharSequence?
    public var icon: Icon?
    public var flags: Int32

    /// What to launch when the user picks the suggestion.
    public var pendingIntent: PendingIntent?

    public init(
        id: String?, title: CharSequence? = nil, summary: CharSequence? = nil, icon: Icon? = nil, flags: Int32 = 0,
        pendingIntent: PendingIntent? = nil
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.icon = icon
        self.flags = flags
        self.pendingIntent = pendingIntent
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            id: try reader.readString(), title: try reader.readCharSequence(), summary: try reader.readCharSequence(),
            icon: try reader.readParcelable(Icon.self), flags: try reader.readInt32(),
            pendingIntent: try reader.readParcelable(PendingIntent.self)
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(id)
        try parcel.appendCharSequence(title)
        try parcel.appendCharSequence(summary)
        try parcel.appendParcelable(icon)
        parcel.append(flags)
        try parcel.appendParcelable(pendingIntent)
    }
}
