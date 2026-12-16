import Binder

/// `android.window.StartingWindowInfo`: what to show while an app starts.
///
/// Matches `StartingWindowInfo.writeToParcel` for ``AndroidRelease/current``:
///
/// | Release | Change |
/// |---|---|
/// | 12 | the task, activity, type, window underneath, main window, theme, keyguard and snapshot |
/// | 12L | ``requestedVisibilities`` added |
/// | 14 | ``requestedVisibleTypes`` in their place; ``appToken``, the callback and ``rootSurface`` added |
/// | 15 | ``taskBounds`` added after the task |
/// | 16 | the window underneath removed |
///
/// The snapshot is a `TaskSnapshot`, which has a graphics buffer and is not
/// supported: it is written as null, and reading one throws.
public struct StartingWindowInfo: BinderParcelable, Equatable, Sendable {

    public var taskInfo: ActivityManager.RunningTaskInfo?

    /// Android 15 and later.
    public var taskBounds = Rect()

    /// The activity, when it is not the one on top in ``taskInfo``.
    public var targetActivityInfo: ActivityInfo?

    /// `TYPE_PARAMETER_*` bits.
    public var typeParameter: Int32 = 0

    /// The insets and layout of the opaque window on top. Through Android 15.
    public var topOpaqueWindowInsetsState: InsetsState?
    public var topOpaqueWindowLayoutParams: WindowManager.LayoutParams?

    public var mainWindowLayoutParams: WindowManager.LayoutParams?

    /// `0` for the theme of the activity.
    public var splashScreenThemeResourceId: Int32 = 0
    public var isKeyguardOccluded = false

    /// Whether the app wants each `InsetsState.ITYPE_*` visible, for those it
    /// said so of. Android 12L and 13.
    public var requestedVisibilities: [Int32: Bool] = [:]

    /// The `WindowInsets.Type` bits that the app wants visible: at first all
    /// but the keyboard. Android 14 and later.
    public var requestedVisibleTypes: Int32 = ~8

    /// Android 14 and later, as are the next two.
    @SameBinder public var appToken: (any IBinder)? = nil

    /// The `IWindowlessStartingSurfaceCallback` to give the surface to.
    @SameBinder public var windowlessStartingSurfaceCallback: (any IBinder)? = nil
    public var rootSurface: SurfaceControl?

    public init(taskInfo: ActivityManager.RunningTaskInfo?) {
        self.taskInfo = taskInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        taskInfo = try reader.readPresent(ActivityManager.RunningTaskInfo.self)
        if release >= .android15 { taskBounds = try Rect(from: &reader) }
        targetActivityInfo = try reader.readPresent(ActivityInfo.self)
        typeParameter = try reader.readInt32()
        if release < .android16 {
            topOpaqueWindowInsetsState = try reader.readPresent(InsetsState.self)
            topOpaqueWindowLayoutParams = try reader.readPresent(WindowManager.LayoutParams.self)
        }
        mainWindowLayoutParams = try reader.readPresent(WindowManager.LayoutParams.self)
        splashScreenThemeResourceId = try reader.readInt32()
        isKeyguardOccluded = try reader.readBool()
        guard try reader.readInt32() == 0 else { throw StartingWindowInfoError.unsupportedTaskSnapshot }
        if release >= .android14 {
            requestedVisibleTypes = try reader.readInt32()
            appToken = try reader.readStrongBinder()
            windowlessStartingSurfaceCallback = try reader.readStrongBinder()
            rootSurface = try reader.readPresent(SurfaceControl.self)
        } else if release >= .android12L {
            let visibilities = try reader.readInt32Array() ?? []
            guard visibilities.count == Self.insetsTypeCount else {
                throw ParcelError.invalidLength(Int32(visibilities.count))
            }
            for (type, visibility) in visibilities.enumerated() where visibility != 0 {
                requestedVisibilities[Int32(type)] = visibility == 1
            }
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try parcel.appendPresent(taskInfo)
        if release >= .android15 { try taskBounds.write(to: &parcel) }
        try parcel.appendPresent(targetActivityInfo)
        parcel.append(typeParameter)
        if release < .android16 {
            try parcel.appendPresent(topOpaqueWindowInsetsState)
            try parcel.appendPresent(topOpaqueWindowLayoutParams)
        }
        try parcel.appendPresent(mainWindowLayoutParams)
        parcel.append(splashScreenThemeResourceId)
        parcel.append(isKeyguardOccluded)
        parcel.append(Int32(0))  // snapshot
        if release >= .android14 {
            parcel.append(requestedVisibleTypes)
            parcel.appendStrongBinder(appToken)
            parcel.appendStrongBinder(windowlessStartingSurfaceCallback)
            try parcel.appendPresent(rootSurface)
        } else if release >= .android12L {
            parcel.appendInt32Array((0 ..< Int32(Self.insetsTypeCount)).map { type in
                requestedVisibilities[type].map { $0 ? 1 : -1 } ?? 0
            })
        }
    }

    /// `InsetsState.SIZE`. `InsetsVisibilities` is an array of that length,
    /// and Java throws on any other.
    private static var insetsTypeCount: Int {
        AndroidRelease.current >= .android13 ? 24 : 22
    }
}

/// Thrown when a ``StartingWindowInfo`` cannot be read.
public enum StartingWindowInfoError: Error, Equatable, Sendable {

    /// It has a task snapshot, whose graphics buffer is not supported.
    case unsupportedTaskSnapshot
}
