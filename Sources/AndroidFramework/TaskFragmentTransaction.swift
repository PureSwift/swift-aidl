import Binder

/// `android.window.TaskFragmentTransaction`: what happened to the task
/// fragments that an app organizes.
///
/// Matches `TaskFragmentTransaction.writeToParcel`, unchanged from Android
/// 14, which added it, through 16. Its parts match theirs for
/// ``AndroidRelease/current``.
public struct TaskFragmentTransaction: BinderParcelable, Equatable, Sendable {

    /// Names the transaction when the organizer has applied it.
    @SameBinder public var token: (any IBinder)? = nil

    public var changes: [Change] = []

    public init(token: (any IBinder)?, changes: [Change] = []) {
        self.token = token
        self.changes = changes
    }

    /// `TaskFragmentTransaction.Change`: one thing that happened. The type says
    /// which of the rest are set.
    public struct Change: BinderParcelable, Equatable, Sendable {

        /// `TYPE_*`.
        public var type: Int32

        @SameBinder public var taskFragmentToken: (any IBinder)? = nil
        public var taskFragmentInfo: TaskFragmentInfo?
        public var taskId: Int32 = 0
        @SameBinder public var errorCallbackToken: (any IBinder)? = nil
        public var errorBundle: Bundle?
        public var activityIntent: Intent?
        @SameBinder public var activityToken: (any IBinder)? = nil
        public var taskFragmentParentInfo: TaskFragmentParentInfo?

        /// Android 15 and later.
        public var surfaceControl: SurfaceControl?

        /// The activity that the new one was next to. Android 15 and later.
        @SameBinder public var otherActivityToken: (any IBinder)? = nil

        public init(type: Int32) {
            self.type = type
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            type = try reader.readInt32()
            taskFragmentToken = try reader.readStrongBinder()
            taskFragmentInfo = try reader.readPresent(TaskFragmentInfo.self)
            taskId = try reader.readInt32()
            errorCallbackToken = try reader.readStrongBinder()
            errorBundle = try reader.readBundle()
            activityIntent = try reader.readPresent(Intent.self)
            activityToken = try reader.readStrongBinder()
            taskFragmentParentInfo = try reader.readPresent(TaskFragmentParentInfo.self)
            if release >= .android15 {
                surfaceControl = try reader.readPresent(SurfaceControl.self)
                otherActivityToken = try reader.readStrongBinder()
            }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(type)
            parcel.appendStrongBinder(taskFragmentToken)
            try parcel.appendPresent(taskFragmentInfo)
            parcel.append(taskId)
            parcel.appendStrongBinder(errorCallbackToken)
            try parcel.appendBundle(errorBundle)
            try parcel.appendPresent(activityIntent)
            parcel.appendStrongBinder(activityToken)
            try parcel.appendPresent(taskFragmentParentInfo)
            if release >= .android15 {
                try parcel.appendPresent(surfaceControl)
                parcel.appendStrongBinder(otherActivityToken)
            }
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        token = try reader.readStrongBinder()
        changes = try reader.readTypedArray(Change.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStrongBinder(token)
        try parcel.appendTypedArray(changes)
    }
}

/// `android.window.TaskFragmentInfo`: the state of a part of a task.
///
/// Matches `TaskFragmentInfo.writeToParcel` from Android 14. Earlier ones
/// differ and are not supported.
public struct TaskFragmentInfo: BinderParcelable, Equatable, Sendable {

    /// The organizer's name for the fragment.
    @SameBinder public var fragmentToken: (any IBinder)? = nil

    public var token: WindowContainerToken?
    public var configuration: Configuration = Configuration()
    public var runningActivityCount: Int32 = 0
    public var isVisible = false

    /// The tokens of the app's own activities in the fragment.
    @SameBinders public var activities: [any IBinder] = []

    /// Those of them that asked to be in it.
    @SameBinders public var inRequestedTaskFragmentActivities: [any IBinder] = []

    public var positionInParent: Point = Point()
    public var isTaskClearedForReuse = false
    public var isTaskFragmentClearedForPip = false
    public var isClearedForReorderActivityToFront = false
    public var minimumDimensions: Point = Point()

    /// Android 16 and later.
    public var isTopNonFinishingChild = false

    public init(fragmentToken: (any IBinder)?, token: WindowContainerToken?) {
        self.fragmentToken = fragmentToken
        self.token = token
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        fragmentToken = try reader.readStrongBinder()
        token = try reader.readPresent(WindowContainerToken.self)
        configuration = try Configuration(from: &reader)
        runningActivityCount = try reader.readInt32()
        isVisible = try reader.readBool()
        activities = try reader.readBinderList() ?? []
        inRequestedTaskFragmentActivities = try reader.readBinderList() ?? []
        positionInParent = try Point(from: &reader)
        isTaskClearedForReuse = try reader.readBool()
        isTaskFragmentClearedForPip = try reader.readBool()
        isClearedForReorderActivityToFront = try reader.readBool()
        minimumDimensions = try Point(from: &reader)
        if release >= .android16 { isTopNonFinishingChild = try reader.readBool() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendStrongBinder(fragmentToken)
        try parcel.appendPresent(token)
        try configuration.write(to: &parcel)
        parcel.append(runningActivityCount)
        parcel.append(isVisible)
        parcel.appendBinderList(activities)
        parcel.appendBinderList(inRequestedTaskFragmentActivities)
        try positionInParent.write(to: &parcel)
        parcel.append(isTaskClearedForReuse)
        parcel.append(isTaskFragmentClearedForPip)
        parcel.append(isClearedForReorderActivityToFront)
        try minimumDimensions.write(to: &parcel)
        if release >= .android16 { parcel.append(isTopNonFinishingChild) }
    }
}

/// `android.window.TaskFragmentParentInfo`: the state of the task that a
/// fragment is in.
///
/// Matches `TaskFragmentParentInfo.writeToParcel` for
/// ``AndroidRelease/current``, from Android 14, which added it.
public struct TaskFragmentParentInfo: BinderParcelable, Equatable, Sendable {

    public var configuration: Configuration = Configuration()
    public var displayId: Int32 = 0

    /// Android 16 and later.
    public var taskId: Int32 = 0

    public var isVisible = false

    /// The task has an activity outside any fragment. Android 15 and later.
    public var hasDirectActivity = false

    /// Android 15 and later.
    public var decorSurface: SurfaceControl?

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        configuration = try Configuration(from: &reader)
        displayId = try reader.readInt32()
        if release >= .android16 { taskId = try reader.readInt32() }
        isVisible = try reader.readBool()
        if release >= .android15 {
            hasDirectActivity = try reader.readBool()
            decorSurface = try reader.readPresent(SurfaceControl.self)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try configuration.write(to: &parcel)
        parcel.append(displayId)
        if release >= .android16 { parcel.append(taskId) }
        parcel.append(isVisible)
        if release >= .android15 {
            parcel.append(hasDirectActivity)
            try parcel.appendPresent(decorSurface)
        }
    }
}
