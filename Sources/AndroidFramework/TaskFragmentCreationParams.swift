import Binder

/// `android.window.TaskFragmentCreationParams`: what a new task fragment is
/// created with. Android 13 is the first release here to send it.
///
/// Matches `TaskFragmentCreationParams.writeToParcel` for
/// ``AndroidRelease/current``:
///
/// | Android | Changes |
/// |---|---|
/// | 13 | organizer, fragment token, owner token, initial bounds (in place), windowing mode |
/// | 14 | the bounds become relative to the parent; adds the paired primary fragment and activity tokens |
/// | 15 | adds allowing a transition when empty, and the orientation override |
/// | 16 | adds the configuration change mask |
public struct TaskFragmentCreationParams: BinderParcelable, Hashable, Sendable {

    public var organizer: TaskFragmentOrganizerToken
    public var fragmentToken: BinderToken?
    public var ownerToken: BinderToken?

    /// Absolute on Android 13, relative to the parent task since 14.
    public var initialBounds = Rect()

    /// `WindowConfiguration.WINDOWING_MODE_*`.
    public var windowingMode: Int32 = 0

    /// Android 14 added it, as it did the next.
    public var pairedPrimaryFragmentToken: BinderToken?
    public var pairedActivityToken: BinderToken?

    /// Android 15 added it, as it did the next.
    public var allowsTransitionWhenEmpty: Bool = false

    /// `ActivityInfo.SCREEN_ORIENTATION_*`, `-1` for unset.
    public var overrideOrientation: Int32 = -1

    /// `ActivityInfo.CONFIG_*`. Android 16 added it.
    public var configurationChangeMask: Int32 = 0

    public init(organizer: TaskFragmentOrganizerToken, fragmentToken: BinderToken?, ownerToken: BinderToken?) {
        self.organizer = organizer
        self.fragmentToken = fragmentToken
        self.ownerToken = ownerToken
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(organizer: try TaskFragmentOrganizerToken(from: &reader), fragmentToken: try reader.readToken(), ownerToken: try reader.readToken())
        initialBounds = try Rect(from: &reader)
        windowingMode = try reader.readInt32()
        guard release >= .android14 else { return }
        pairedPrimaryFragmentToken = try reader.readToken()
        pairedActivityToken = try reader.readToken()
        guard release >= .android15 else { return }
        allowsTransitionWhenEmpty = try reader.readBool()
        overrideOrientation = try reader.readInt32()
        if release >= .android16 { configurationChangeMask = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try organizer.write(to: &parcel)
        parcel.appendToken(fragmentToken)
        parcel.appendToken(ownerToken)
        try initialBounds.write(to: &parcel)
        parcel.append(windowingMode)
        guard release >= .android14 else { return }
        parcel.appendToken(pairedPrimaryFragmentToken)
        parcel.appendToken(pairedActivityToken)
        guard release >= .android15 else { return }
        parcel.append(allowsTransitionWhenEmpty)
        parcel.append(overrideOrientation)
        if release >= .android16 { parcel.append(configurationChangeMask) }
    }
}
