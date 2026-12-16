import Binder

/// `android.view.RemoteAnimationTarget`: an app or window for another process
/// to animate.
///
/// Matches `RemoteAnimationTarget.writeToParcel` for
/// ``AndroidRelease/current``:
///
/// | Release | Change |
/// |---|---|
/// | 11 | layers, rectangles and the configuration by Java class name |
/// | 12 | the same as typed objects; ``taskInfo`` and ``windowType`` added |
/// | 12L | ``allowsEnterPictureInPicture`` and ``hasAnimatingParent`` added |
/// | 13 | ``backgroundColor`` added |
/// | 14 | ``showsBackdrop``, ``willShowImeOnTarget`` and ``rotationChange`` added |
public struct RemoteAnimationTarget: BinderParcelable, Equatable, Sendable {

    public var taskId: Int32

    /// `MODE_OPENING` (`0`), `MODE_CLOSING` (`1`) or `MODE_CHANGING` (`2`).
    public var mode: Int32

    /// The layer to animate.
    public var leash: SurfaceControl?

    public var isTranslucent = false

    /// What to show of the layer, in its own coordinates.
    public var clipRect: Rect?

    /// The insets of the window's content.
    public var contentInsets: Rect?

    /// Where this is in the order of layers, from back to front.
    public var prefixOrderIndex: Int32 = 0

    /// Where the layer is in its parent.
    public var position: Point?

    /// The bounds in the parent, in the window that contains this, and on the
    /// screen.
    public var localBounds: Rect?
    public var sourceContainerBounds: Rect?
    public var screenSpaceBounds: Rect?

    public var windowConfiguration: WindowConfiguration?

    /// The task is left out of the recent apps.
    public var isNotInRecents = false

    /// What it looked like before, and where, for one that changes.
    public var startLeash: SurfaceControl?
    public var startBounds: Rect?

    /// Android 12 and later.
    public var taskInfo: ActivityManager.RunningTaskInfo?

    /// Android 12L and later.
    public var allowsEnterPictureInPicture = false

    /// `WindowManager.LayoutParams.TYPE_*`, or `-1`. Android 12 and later.
    public var windowType: Int32 = -1

    /// A parent is animating too. Android 12L and later.
    public var hasAnimatingParent = false

    /// An ARGB color. Android 13 and later.
    public var backgroundColor: Int32 = 0

    /// Android 14 and later.
    public var showsBackdrop = false
    public var willShowImeOnTarget = false

    /// The change of `Surface.ROTATION_*`. Android 14 and later.
    public var rotationChange: Int32 = 0

    public init(taskId: Int32, mode: Int32, leash: SurfaceControl?) {
        self.taskId = taskId
        self.mode = mode
        self.leash = leash
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(
            taskId: try reader.readInt32(), mode: try reader.readInt32(),
            leash: try reader.readNamedOrPresent(SurfaceControl.self)
        )
        isTranslucent = try reader.readBool()
        clipRect = try reader.readNamedOrPresent(Rect.self)
        contentInsets = try reader.readNamedOrPresent(Rect.self)
        prefixOrderIndex = try reader.readInt32()
        position = try reader.readNamedOrPresent(Point.self)
        localBounds = try reader.readNamedOrPresent(Rect.self)
        sourceContainerBounds = try reader.readNamedOrPresent(Rect.self)
        screenSpaceBounds = try reader.readNamedOrPresent(Rect.self)
        windowConfiguration = try reader.readNamedOrPresent(WindowConfiguration.self)
        isNotInRecents = try reader.readBool()
        startLeash = try reader.readNamedOrPresent(SurfaceControl.self)
        startBounds = try reader.readNamedOrPresent(Rect.self)
        guard release >= .android12 else { return }
        taskInfo = try reader.readPresent(ActivityManager.RunningTaskInfo.self)
        if release >= .android12L { allowsEnterPictureInPicture = try reader.readBool() }
        windowType = try reader.readInt32()
        if release >= .android12L { hasAnimatingParent = try reader.readBool() }
        if release >= .android13 { backgroundColor = try reader.readInt32() }
        if release >= .android14 {
            showsBackdrop = try reader.readBool()
            willShowImeOnTarget = try reader.readBool()
            rotationChange = try reader.readInt32()
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(taskId)
        parcel.append(mode)
        try parcel.appendNamedOrPresent(leash)
        parcel.append(isTranslucent)
        try parcel.appendNamedOrPresent(clipRect)
        try parcel.appendNamedOrPresent(contentInsets)
        parcel.append(prefixOrderIndex)
        try parcel.appendNamedOrPresent(position)
        try parcel.appendNamedOrPresent(localBounds)
        try parcel.appendNamedOrPresent(sourceContainerBounds)
        try parcel.appendNamedOrPresent(screenSpaceBounds)
        try parcel.appendNamedOrPresent(windowConfiguration)
        parcel.append(isNotInRecents)
        try parcel.appendNamedOrPresent(startLeash)
        try parcel.appendNamedOrPresent(startBounds)
        guard release >= .android12 else { return }
        try parcel.appendPresent(taskInfo)
        if release >= .android12L { parcel.append(allowsEnterPictureInPicture) }
        parcel.append(windowType)
        if release >= .android12L { parcel.append(hasAnimatingParent) }
        if release >= .android13 { parcel.append(backgroundColor) }
        if release >= .android14 {
            parcel.append(showsBackdrop)
            parcel.append(willShowImeOnTarget)
            parcel.append(rotationChange)
        }
    }
}
