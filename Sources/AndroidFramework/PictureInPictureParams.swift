import Binder

/// `android.app.PictureInPictureParams`: how an activity appears in
/// picture-in-picture.
///
/// Matches `PictureInPictureParams.writeToParcel` for
/// ``AndroidRelease/current``. Each optional field is behind a presence
/// marker:
///
/// | Release | Change |
/// |---|---|
/// | 11 | aspect ratio, user actions by Java class name, source rect hint |
/// | 12 | user actions as a typed list; ``autoEnterEnabled`` and ``seamlessResizeEnabled`` added |
/// | 13 | ``expandedAspectRatio``, ``closeAction``, ``title``, ``subtitle`` and ``isLaunchIntoPip`` added |
public struct PictureInPictureParams: BinderParcelable, Equatable, Sendable {

    public var aspectRatio: Rational?

    /// Android 13 and later.
    public var expandedAspectRatio: Rational?

    public var userActions: [RemoteAction]?

    /// Android 13 and later.
    public var closeAction: RemoteAction?

    public var sourceRectHint: Rect?

    /// Android 12 and later.
    public var autoEnterEnabled: Bool?

    /// Android 12 and later.
    public var seamlessResizeEnabled: Bool?

    /// Android 13 and later.
    public var title: CharSequence?

    /// Android 13 and later.
    public var subtitle: CharSequence?

    /// Android 13 and later.
    public var isLaunchIntoPip: Bool?

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        aspectRatio = try Self.readRational(&reader)
        if release >= .android13 { expandedAspectRatio = try Self.readRational(&reader) }
        if try reader.readInt32() != 0 {
            userActions = release >= .android12
                ? try reader.readTypedArray(RemoteAction.self) : try reader.readParcelableArray(RemoteAction.self)
        }
        if release >= .android13 { closeAction = try reader.readPresent(RemoteAction.self) }
        sourceRectHint = try reader.readPresent(Rect.self)
        if release >= .android12 {
            autoEnterEnabled = try reader.readInt32() != 0 ? try reader.readBool() : nil
            seamlessResizeEnabled = try reader.readInt32() != 0 ? try reader.readBool() : nil
        }
        if release >= .android13 {
            title = try reader.readInt32() != 0 ? try reader.readCharSequence() : nil
            subtitle = try reader.readInt32() != 0 ? try reader.readCharSequence() : nil
            isLaunchIntoPip = try reader.readInt32() != 0 ? try reader.readBool() : nil
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        Self.appendRational(aspectRatio, to: &parcel)
        if release >= .android13 { Self.appendRational(expandedAspectRatio, to: &parcel) }
        if let userActions {
            parcel.append(Int32(1))
            if release >= .android12 {
                try parcel.appendTypedArray(userActions)
            } else {
                try parcel.appendParcelableArray(userActions)
            }
        } else {
            parcel.append(Int32(0))
        }
        if release >= .android13 { try parcel.appendPresent(closeAction) }
        try parcel.appendPresent(sourceRectHint)
        if release >= .android12 {
            Self.appendOptional(autoEnterEnabled, to: &parcel)
            Self.appendOptional(seamlessResizeEnabled, to: &parcel)
        }
        if release >= .android13 {
            if let title {
                parcel.append(Int32(1))
                try parcel.appendCharSequence(title)
            } else {
                parcel.append(Int32(0))
            }
            if let subtitle {
                parcel.append(Int32(1))
                try parcel.appendCharSequence(subtitle)
            } else {
                parcel.append(Int32(0))
            }
            Self.appendOptional(isLaunchIntoPip, to: &parcel)
        }
    }

    private static func readRational(_ reader: inout Parcel.Reader) throws -> Rational? {
        try reader.readInt32() != 0 ? Rational(numerator: try reader.readInt32(), denominator: try reader.readInt32()) : nil
    }

    private static func appendRational(_ rational: Rational?, to parcel: inout Parcel) {
        guard let rational else {
            parcel.append(Int32(0))
            return
        }
        parcel.append(Int32(1))
        parcel.append(rational.numerator)
        parcel.append(rational.denominator)
    }

    private static func appendOptional(_ value: Bool?, to parcel: inout Parcel) {
        guard let value else {
            parcel.append(Int32(0))
            return
        }
        parcel.append(Int32(1))
        parcel.append(value)
    }
}

/// `android.util.Rational`: a ratio of two integers, such as an aspect ratio.
public struct Rational: Hashable, Sendable {

    public var numerator: Int32
    public var denominator: Int32

    public init(numerator: Int32, denominator: Int32) {
        self.numerator = numerator
        self.denominator = denominator
    }
}

/// `android.app.RemoteAction`: an action with an icon and title that another
/// process shows, such as a picture-in-picture button.
///
/// Matches `RemoteAction.writeToParcel`, the same from Android 11 through 16:
/// the icon, the title and content description as `CharSequence`s, the
/// `PendingIntent` to send, then whether it is enabled and shows its icon.
public struct RemoteAction: BinderParcelable, Equatable, Sendable {

    public var icon: Icon
    public var title: CharSequence?
    public var contentDescription: CharSequence?
    public var actionIntent: PendingIntent
    public var isEnabled = true
    public var shouldShowIcon = true

    public init(icon: Icon, title: CharSequence?, contentDescription: CharSequence?, actionIntent: PendingIntent) {
        self.icon = icon
        self.title = title
        self.contentDescription = contentDescription
        self.actionIntent = actionIntent
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            icon: try Icon(from: &reader), title: try reader.readCharSequence(),
            contentDescription: try reader.readCharSequence(), actionIntent: try PendingIntent(from: &reader)
        )
        isEnabled = try reader.readBool()
        shouldShowIcon = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        try icon.write(to: &parcel)
        try parcel.appendCharSequence(title)
        try parcel.appendCharSequence(contentDescription)
        try actionIntent.write(to: &parcel)
        parcel.append(isEnabled)
        parcel.append(shouldShowIcon)
    }
}
