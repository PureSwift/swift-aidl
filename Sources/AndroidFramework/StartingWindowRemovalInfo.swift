import Binder

/// `android.window.StartingWindowRemovalInfo`: how to take away the window
/// shown while an app started.
///
/// Matches `StartingWindowRemovalInfo.writeToParcel` for
/// ``AndroidRelease/current``, from Android 12L, which added it.
public struct StartingWindowRemovalInfo: BinderParcelable, Hashable, Sendable {

    public var taskId: Int32

    /// What to animate, the app's window.
    public var windowAnimationLeash: SurfaceControl?

    /// Where that window is.
    public var mainFrame: Rect?

    public var playsRevealAnimation = false

    /// `DEFER_MODE_*`: whether to wait for the keyboard, which before Android
    /// 14 was `true` or `false`.
    public var deferRemoveMode: Int32 = 0

    /// Android 14 and later.
    public var roundedCornerRadius: Float = 0

    /// Android 14 and later.
    public var isWindowlessSurface = false

    /// Android 14 and later.
    public var removesImmediately = false

    public init(taskId: Int32) {
        self.taskId = taskId
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        taskId = try reader.readInt32()
        windowAnimationLeash = try reader.readPresent(SurfaceControl.self)
        mainFrame = try reader.readPresent(Rect.self)
        playsRevealAnimation = try reader.readBool()
        deferRemoveMode = try reader.readInt32()
        if release >= .android14 {
            roundedCornerRadius = try reader.readFloat()
            isWindowlessSurface = try reader.readBool()
            removesImmediately = try reader.readBool()
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(taskId)
        try parcel.appendPresent(windowAnimationLeash)
        try parcel.appendPresent(mainFrame)
        parcel.append(playsRevealAnimation)
        parcel.append(deferRemoveMode)
        if release >= .android14 {
            parcel.appendFloat(roundedCornerRadius)
            parcel.append(isWindowlessSurface)
            parcel.append(removesImmediately)
        }
    }
}
