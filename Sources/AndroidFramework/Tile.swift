import Binder

/// `android.service.quicksettings.Tile`: what a quick settings tile shows.
///
/// Matches `Tile.writeToParcel` for ``AndroidRelease/current``: the ``Icon``
/// and, from Android 14, the ``PendingIntent``, each in place behind whether
/// there is one, the state as an `int32`, then the texts as `CharSequence`s
/// (plain text only), to which Android 15 adds the default label.
public struct Tile: BinderParcelable, Equatable, Sendable {

    public var icon: Icon?

    /// Opens an activity when the user taps the tile. Not written before
    /// Android 14.
    public var activityLaunchForClick: PendingIntent?

    /// `STATE_UNAVAILABLE` (`0`), `STATE_INACTIVE` (`1`) or `STATE_ACTIVE`
    /// (`2`).
    public var state: Int32
    public var label: String?

    /// Shown when ``label`` is nil. Not written before Android 15.
    public var defaultLabel: String?
    public var subtitle: String?
    public var contentDescription: String?
    public var stateDescription: String?

    public init(
        icon: Icon? = nil, activityLaunchForClick: PendingIntent? = nil, state: Int32 = 2, label: String? = nil,
        defaultLabel: String? = nil, subtitle: String? = nil, contentDescription: String? = nil,
        stateDescription: String? = nil
    ) {
        self.icon = icon
        self.activityLaunchForClick = activityLaunchForClick
        self.state = state
        self.label = label
        self.defaultLabel = defaultLabel
        self.subtitle = subtitle
        self.contentDescription = contentDescription
        self.stateDescription = stateDescription
    }

    public init(from reader: inout Parcel.Reader) throws {
        icon = try reader.readPresent(Icon.self)
        activityLaunchForClick = AndroidRelease.current >= .android14 ? try reader.readPresent(PendingIntent.self) : nil
        state = try reader.readInt32()
        label = try reader.readCharSequence()
        defaultLabel = AndroidRelease.current >= .android15 ? try reader.readCharSequence() : nil
        subtitle = try reader.readCharSequence()
        contentDescription = try reader.readCharSequence()
        stateDescription = try reader.readCharSequence()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(icon)
        if AndroidRelease.current >= .android14 { try parcel.appendPresent(activityLaunchForClick) }
        parcel.append(state)
        parcel.appendCharSequence(label)
        if AndroidRelease.current >= .android15 { parcel.appendCharSequence(defaultLabel) }
        parcel.appendCharSequence(subtitle)
        parcel.appendCharSequence(contentDescription)
        parcel.appendCharSequence(stateDescription)
    }
}
