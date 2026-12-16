import Binder

/// `android.window.TransitionInfo`: what changes on screen in a transition, for
/// the process that animates it.
///
/// Matches `TransitionInfo.writeToParcel` for ``AndroidRelease/current``:
///
/// | Release | Change |
/// |---|---|
/// | 12 | the type, flags, changes as a `writeList`, and one root |
/// | 12L | the changes as a typed list; ``options`` added |
/// | 14 | a list of roots, ``debugId`` and ``track`` |
/// | 16 | ``options`` removed, since each change has its own from 15 |
public struct TransitionInfo: BinderParcelable, Equatable, Sendable {

    /// `WindowManager.TRANSIT_*`.
    public var type: Int32

    /// `WindowManager.TRANSIT_FLAG_*`.
    public var flags: Int32

    /// The windows that change, from front to back.
    public var changes: [Change] = []

    /// The layers to put the animation in. Before Android 14 there is always
    /// one: the first is sent, or a released surface if there are none.
    public var roots: [Root] = []

    /// Android 12L through 15.
    public var options: AnimationOptions?

    /// Identifies the transition in logs. Android 14 and later.
    public var debugId: Int32 = -1

    /// Transitions on different tracks can play at once. Android 14 and later.
    public var track: Int32 = 0

    public init(type: Int32, flags: Int32 = 0) {
        self.type = type
        self.flags = flags
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(type: try reader.readInt32(), flags: try reader.readInt32())
        changes = release >= .android12L
            ? try reader.readTypedArray(Change.self) ?? [] : try reader.readParcelableList(Change.self) ?? []
        if release >= .android14 {
            roots = try reader.readTypedArray(Root.self) ?? []
        } else {
            roots = [Root(leash: try SurfaceControl(from: &reader), offset: try Point(from: &reader))]
        }
        if release >= .android12L, release < .android16 { options = try reader.readPresent(AnimationOptions.self) }
        if release >= .android14 {
            debugId = try reader.readInt32()
            track = try reader.readInt32()
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(type)
        parcel.append(flags)
        if release >= .android12L {
            try parcel.appendTypedArray(changes)
        } else {
            try parcel.appendParcelableList(changes)
        }
        if release >= .android14 {
            try parcel.appendTypedArray(roots)
        } else {
            let root = roots.first ?? Root(leash: SurfaceControl(layer: nil))
            try root.leash.write(to: &parcel)
            try root.offset.write(to: &parcel)
        }
        if release >= .android12L, release < .android16 { try parcel.appendPresent(options) }
        if release >= .android14 {
            parcel.append(debugId)
            parcel.append(track)
        }
    }
}

// MARK: - Roots

public extension TransitionInfo {

    /// `TransitionInfo.Root`: the layer to animate in on one display.
    struct Root: BinderParcelable, Equatable, Sendable {

        /// The display it is on, or `-1` if unknown, as it is before Android
        /// 14.
        public var displayId: Int32

        public var leash: SurfaceControl

        /// Where the layer is on the display.
        public var offset: Point

        public init(displayId: Int32 = -1, leash: SurfaceControl, offset: Point = Point()) {
            self.displayId = displayId
            self.leash = leash
            self.offset = offset
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(
                displayId: try reader.readInt32(), leash: try SurfaceControl(from: &reader),
                offset: try Point(from: &reader)
            )
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(displayId)
            try leash.write(to: &parcel)
            try offset.write(to: &parcel)
        }
    }
}

// MARK: - Changes

public extension TransitionInfo {

    /// `TransitionInfo.Change`: how one window container changes.
    ///
    /// Matches `Change.writeToParcel` for ``AndroidRelease/current``:
    ///
    /// | Release | Change |
    /// |---|---|
    /// | 12 | the container, parent, leash, mode, flags, bounds, offset, task and rotations |
    /// | 12L | ``allowsEnterPictureInPicture`` and ``rotationAnimation`` added |
    /// | 13 | ``endFixedRotation`` and ``backgroundColor`` added |
    /// | 14 | ``lastParent``, the displays, and the snapshot added |
    /// | 15 | ``activityComponent`` and ``animationOptions`` added |
    /// | 16 | ``endParentSize`` and ``taskFragmentToken`` added |
    struct Change: JavaParcelable, Equatable {

        public static var javaClassName: String { "android.window.TransitionInfo$Change" }

        /// What changes, or `nil` for a window that is not a container.
        public var container: WindowContainerToken?

        /// The container's parent, if that is changing too.
        public var parent: WindowContainerToken?

        /// The parent before the transition, if it differs. Android 14 and
        /// later.
        public var lastParent: WindowContainerToken?

        /// The layer to animate.
        public var leash: SurfaceControl

        /// `TRANSIT_OPEN`, `TRANSIT_CLOSE`, `TRANSIT_TO_FRONT`,
        /// `TRANSIT_TO_BACK` or `TRANSIT_CHANGE`.
        public var mode: Int32 = 0

        /// `TransitionInfo.FLAG_*`.
        public var flags: Int32 = 0

        /// Where it is on the screen before and after.
        public var startBounds = Rect()
        public var endBounds = Rect()

        /// Where it ends up in its parent.
        public var endRelativeOffset = Point()

        /// Android 16 and later.
        public var endParentSize = Point()

        /// The task, if this is one.
        public var taskInfo: ActivityManager.RunningTaskInfo?

        /// Android 12L and later.
        public var allowsEnterPictureInPicture = false

        /// The displays before and after, or `-1`. Android 14 and later.
        public var startDisplayId: Int32 = -1
        public var endDisplayId: Int32 = -1

        /// `Surface.ROTATION_*` before and after, or `-1`.
        public var startRotation: Int32 = -1
        public var endRotation: Int32 = -1

        /// The rotation it keeps after the transition, if it does not follow
        /// the display's, or `-1`. Android 13 and later.
        public var endFixedRotation: Int32 = -1

        /// `LayoutParams.ROTATION_ANIMATION_*`, or `-1`. Android 12L and
        /// later.
        public var rotationAnimation: Int32 = -1

        /// An ARGB color. Android 13 and later.
        public var backgroundColor: Int32 = 0

        /// What it looked like before, and how bright that is, from `0` to
        /// `1`. Android 14 and later.
        public var snapshot: SurfaceControl?
        public var snapshotLuma: Float = 0

        /// The activity, if this is one. Android 15 and later.
        public var activityComponent: ComponentName?

        /// Android 15 and later.
        public var animationOptions: AnimationOptions?

        /// The client's token of the task fragment, if this is one. Android 16
        /// and later.
        public var taskFragmentToken: BinderToken?

        public init(container: WindowContainerToken?, leash: SurfaceControl) {
            self.container = container
            self.leash = leash
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            let container = try reader.readPresent(WindowContainerToken.self)
            let parent = try reader.readPresent(WindowContainerToken.self)
            let lastParent = release >= .android14 ? try reader.readPresent(WindowContainerToken.self) : nil
            self.init(container: container, leash: try SurfaceControl(from: &reader))
            self.parent = parent
            self.lastParent = lastParent
            mode = try reader.readInt32()
            flags = try reader.readInt32()
            startBounds = try Rect(from: &reader)
            endBounds = try Rect(from: &reader)
            endRelativeOffset = try Point(from: &reader)
            if release >= .android16 { endParentSize = try Point(from: &reader) }
            taskInfo = try reader.readPresent(ActivityManager.RunningTaskInfo.self)
            if release >= .android12L { allowsEnterPictureInPicture = try reader.readBool() }
            if release >= .android14 {
                startDisplayId = try reader.readInt32()
                endDisplayId = try reader.readInt32()
            }
            startRotation = try reader.readInt32()
            endRotation = try reader.readInt32()
            if release >= .android13 { endFixedRotation = try reader.readInt32() }
            if release >= .android12L { rotationAnimation = try reader.readInt32() }
            if release >= .android13 { backgroundColor = try reader.readInt32() }
            if release >= .android14 {
                snapshot = try reader.readPresent(SurfaceControl.self)
                snapshotLuma = try reader.readFloat()
            }
            if release >= .android15 {
                activityComponent = try reader.readPresent(ComponentName.self)
                animationOptions = try reader.readPresent(AnimationOptions.self)
            }
            if release >= .android16 { taskFragmentToken = try reader.readToken() }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            try parcel.appendPresent(container)
            try parcel.appendPresent(parent)
            if release >= .android14 { try parcel.appendPresent(lastParent) }
            try leash.write(to: &parcel)
            parcel.append(mode)
            parcel.append(flags)
            try startBounds.write(to: &parcel)
            try endBounds.write(to: &parcel)
            try endRelativeOffset.write(to: &parcel)
            if release >= .android16 { try endParentSize.write(to: &parcel) }
            try parcel.appendPresent(taskInfo)
            if release >= .android12L { parcel.append(allowsEnterPictureInPicture) }
            if release >= .android14 {
                parcel.append(startDisplayId)
                parcel.append(endDisplayId)
            }
            parcel.append(startRotation)
            parcel.append(endRotation)
            if release >= .android13 { parcel.append(endFixedRotation) }
            if release >= .android12L { parcel.append(rotationAnimation) }
            if release >= .android13 { parcel.append(backgroundColor) }
            if release >= .android14 {
                try parcel.appendPresent(snapshot)
                parcel.appendFloat(snapshotLuma)
            }
            if release >= .android15 {
                try parcel.appendPresent(activityComponent)
                try parcel.appendPresent(animationOptions)
            }
            if release >= .android16 { parcel.appendToken(taskFragmentToken) }
        }
    }
}

// MARK: - Animation options

public extension TransitionInfo {

    /// `TransitionInfo.AnimationOptions`: the animation an app asked for.
    ///
    /// Matches `AnimationOptions.writeToParcel` for
    /// ``AndroidRelease/current``:
    ///
    /// | Release | Change |
    /// |---|---|
    /// | 12L | the type, enter and exit animations, package, bounds and thumbnail |
    /// | 13 | ``backgroundColor`` and ``animations`` added |
    /// | 14 | the custom activity transitions added |
    /// | 15 | ``changeResourceId`` added |
    /// | 16 | ``backgroundColor`` removed and ``userId`` added |
    ///
    /// The thumbnail is a `HardwareBuffer`, which is not supported: it is
    /// written as null, and reading one throws.
    struct AnimationOptions: BinderParcelable, Equatable, Sendable {

        /// `ActivityOptions.ANIM_*`.
        public var type: Int32

        /// The animation resources in the package ``packageName``. For none,
        /// `0`, or from Android 15 `-1`, as they are by default.
        public var enterResourceId: Int32
        public var exitResourceId: Int32

        /// Android 15 and later.
        public var changeResourceId: Int32 = -1

        public var overridesTaskTransition = false
        public var packageName: String?
        public var transitionBounds = Rect()

        /// `WindowManager.LayoutParams.windowAnimations`. Android 13 and later.
        public var animations: Int32 = 0

        /// An ARGB color. Android 13 through 15.
        public var backgroundColor: Int32 = 0

        /// Android 14 and later.
        public var customOpenTransition: CustomActivityTransition?
        public var customCloseTransition: CustomActivityTransition?

        /// The user the package is installed for. Android 16 and later.
        public var userId: Int32 = 0

        public init(type: Int32) {
            self.type = type
            enterResourceId = AndroidRelease.current >= .android15 ? -1 : 0
            exitResourceId = enterResourceId
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            self.init(type: try reader.readInt32())
            enterResourceId = try reader.readInt32()
            if release >= .android15 { changeResourceId = try reader.readInt32() }
            exitResourceId = try reader.readInt32()
            if release >= .android13, release < .android16 { backgroundColor = try reader.readInt32() }
            overridesTaskTransition = try reader.readBool()
            packageName = try reader.readString()
            transitionBounds = try Rect(from: &reader)
            guard try reader.readInt32() == 0 else { throw TransitionInfoError.unsupportedThumbnail }
            if release >= .android13 { animations = try reader.readInt32() }
            if release >= .android14 {
                customOpenTransition = try reader.readPresent(CustomActivityTransition.self)
                customCloseTransition = try reader.readPresent(CustomActivityTransition.self)
            }
            if release >= .android16 { userId = try reader.readInt32() }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(type)
            parcel.append(enterResourceId)
            if release >= .android15 { parcel.append(changeResourceId) }
            parcel.append(exitResourceId)
            if release >= .android13, release < .android16 { parcel.append(backgroundColor) }
            parcel.append(overridesTaskTransition)
            parcel.appendOptionalString(packageName)
            try transitionBounds.write(to: &parcel)
            parcel.append(Int32(0))  // thumbnail
            if release >= .android13 { parcel.append(animations) }
            if release >= .android14 {
                try parcel.appendPresent(customOpenTransition)
                try parcel.appendPresent(customCloseTransition)
            }
            if release >= .android16 { parcel.append(userId) }
        }
    }

    /// `AnimationOptions.CustomActivityTransition`: what
    /// `Activity.overrideActivityTransition` set.
    ///
    /// Matches `CustomActivityTransition.writeToParcel`, unchanged from
    /// Android 14, which added it, through 16.
    struct CustomActivityTransition: BinderParcelable, Hashable, Sendable {

        public var enterResourceId: Int32
        public var exitResourceId: Int32

        /// An ARGB color.
        public var backgroundColor: Int32

        public init(enterResourceId: Int32, exitResourceId: Int32, backgroundColor: Int32 = 0) {
            self.enterResourceId = enterResourceId
            self.exitResourceId = exitResourceId
            self.backgroundColor = backgroundColor
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(
                enterResourceId: try reader.readInt32(), exitResourceId: try reader.readInt32(),
                backgroundColor: try reader.readInt32()
            )
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(enterResourceId)
            parcel.append(exitResourceId)
            parcel.append(backgroundColor)
        }
    }
}

/// Errors reading a ``TransitionInfo``.
public enum TransitionInfoError: Error, Equatable, Sendable {

    /// Animation options have a thumbnail, a `HardwareBuffer`, which cannot be
    /// read.
    case unsupportedThumbnail
}
