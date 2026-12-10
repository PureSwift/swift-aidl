import Binder

extension ActivityManager {

    /// `ActivityManager.RunningTaskInfo`: a task as `getTasks` and the task
    /// organizer report it.
    ///
    /// Matches `RunningTaskInfo.writeToParcel`: the ID, then the ``TaskInfo``.
    /// The task's fields can be used directly on it, such as `info.taskId`.
    @dynamicMemberLookup
    public struct RunningTaskInfo: BinderParcelable, Equatable, Sendable {

        /// The task ID, as `getTasks` reported it before `taskId` existed.
        public var id: Int32

        public var task: TaskInfo

        public init(id: Int32, task: TaskInfo) {
            self.id = id
            self.task = task
        }

        public subscript<Value>(dynamicMember keyPath: WritableKeyPath<TaskInfo, Value>) -> Value {
            get { task[keyPath: keyPath] }
            set { task[keyPath: keyPath] = newValue }
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(id: try reader.readInt32(), task: try TaskInfo(from: &reader))
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(id)
            try task.write(to: &parcel)
        }
    }
}

/// `android.app.TaskInfo`: the fields shared by running and recent tasks.
///
/// Matches `TaskInfo.writeToParcel` (`writeTaskToParcel` from Android 16) for
/// ``AndroidRelease/current``. Fields are added, removed and moved in most
/// releases; each field's documentation says which releases carry it, and
/// the others keep their defaults when read.
public struct TaskInfo: BinderParcelable, Equatable, Sendable {

    public var userId: Int32 = 0

    /// Android 11 only.
    public var stackId: Int32 = -1

    public var taskId: Int32 = -1

    /// Android 16 and later.
    public var effectiveUid: Int32 = 0

    public var displayId: Int32 = 0
    public var isRunning = false
    public var baseIntent: Intent?
    public var baseActivity: ComponentName?
    public var topActivity: ComponentName?
    public var origActivity: ComponentName?
    public var realActivity: ComponentName?
    public var numActivities: Int32 = 0

    /// In milliseconds since boot.
    public var lastActiveTime: Int64 = 0

    public var taskDescription: ActivityManager.TaskDescription?

    /// Android 11 through 13.
    public var supportsSplitScreenMultiWindow = false

    /// Android 12 and later.
    public var supportsMultiWindow = false

    /// `ActivityInfo.RESIZE_MODE_*`.
    public var resizeMode: Int32 = 0

    public var configuration = Configuration()

    /// The task's window container. Java always writes one, so writing a task
    /// without one throws ``TaskInfoError/missingToken``.
    public var token: WindowContainerToken?

    /// `WindowConfiguration.ACTIVITY_TYPE_*`.
    public var topActivityType: Int32 = 0

    public var pictureInPictureParams: PictureInPictureParams?

    /// Android 13 and later.
    public var shouldDockBigOverlays = false

    /// Android 13 and later.
    public var launchIntoPipHostTaskId: Int32 = -1

    /// Android 14 and later.
    public var lastParentTaskIdBeforePip: Int32 = -1

    /// Android 12 and later.
    public var displayCutoutInsets: Rect?

    public var topActivityInfo: ActivityInfo?
    public var isResizeable = false

    /// Android 13 and later.
    public var minWidth: Int32 = -1

    /// Android 13 and later.
    public var minHeight: Int32 = -1

    /// Android 13 and later.
    public var defaultMinSize: Int32 = -1

    /// The binders apps passed as launch cookies. Android 12 and later.
    public var launchCookies: [LaunchCookie] = []

    /// Android 12 and later.
    public var positionInParent: Point?

    /// Android 12 and later.
    public var parentTaskId: Int32 = -1

    /// Android 12 and later.
    public var isFocused = false

    /// Android 12 and later.
    public var isVisible = false

    /// Android 14 and later.
    public var isVisibleRequested = false

    /// Android 16 and later.
    public var isTopActivityNoDisplay = false

    /// Android 13 and later.
    public var isSleeping = false

    /// Android 12 through 14; in ``appCompatTaskInfo`` from Android 15.
    public var topActivityInSizeCompat = false

    /// Android 13 and 14; in ``appCompatTaskInfo`` from Android 15.
    public var topActivityEligibleForLetterboxEducation = false

    /// Android 12 and later.
    public var topActivityLocusId: LocusId?

    /// Android 13 and later.
    public var displayAreaFeatureId: Int32 = -1

    /// Android 13 and 14.
    public var cameraCompatControlState: Int32 = 0

    /// Android 14 only; in ``appCompatTaskInfo`` from Android 15.
    public var isLetterboxDoubleTapEnabled = false

    /// Android 14 only.
    public var isFromLetterboxDoubleTap = false

    /// Android 14 only.
    public var topActivityLetterboxVerticalPosition: Int32 = -1

    /// Android 14 only.
    public var topActivityLetterboxHorizontalPosition: Int32 = -1

    /// Android 14 only.
    public var topActivityLetterboxWidth: Int32 = -1

    /// Android 14 only.
    public var topActivityLetterboxHeight: Int32 = -1

    /// Android 15 and later.
    public var isTopActivityTransparent = false

    /// Android 16 and later.
    public var isActivityStackTransparent = false

    /// Android 16 and later.
    public var lastNonFullscreenBounds: Rect?

    /// Android 16 and later.
    public var capturedLink: Uri?

    /// Android 16 and later.
    public var capturedLinkTimestamp: Int64 = 0

    /// `WindowInsets.Type` bits. Android 16 and later.
    public var requestedVisibleTypes: Int32 = 0

    /// Android 16 and later.
    public var topActivityRequestOpenInBrowserEducationTimestamp: Int64 = 0

    /// Android 15 and later.
    public var appCompatTaskInfo: AppCompatTaskInfo?

    /// Android 16 and later.
    public var topActivityMainWindowFrame: Rect?

    /// A launch cookie, compared by binder identity.
    public struct LaunchCookie: Hashable, Sendable {

        public var binder: any IBinder

        public init(_ binder: any IBinder) {
            self.binder = binder
        }

        public static func == (lhs: LaunchCookie, rhs: LaunchCookie) -> Bool {
            lhs.binder === rhs.binder
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(ObjectIdentifier(binder))
        }
    }

    public init(taskId: Int32 = -1, token: WindowContainerToken? = nil) {
        self.taskId = taskId
        self.token = token
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        userId = try reader.readInt32()
        if release < .android12 { stackId = try reader.readInt32() }
        taskId = try reader.readInt32()
        if release >= .android16 { effectiveUid = try reader.readInt32() }
        displayId = try reader.readInt32()
        isRunning = try reader.readBool()
        baseIntent = try reader.readPresent(Intent.self)
        baseActivity = try Self.readComponent(&reader)
        topActivity = try Self.readComponent(&reader)
        origActivity = try Self.readComponent(&reader)
        realActivity = try Self.readComponent(&reader)
        numActivities = try reader.readInt32()
        lastActiveTime = try reader.readInt64()
        taskDescription = try reader.readPresent(ActivityManager.TaskDescription.self)
        if release < .android14 { supportsSplitScreenMultiWindow = try reader.readBool() }
        if release >= .android12 { supportsMultiWindow = try reader.readBool() }
        resizeMode = try reader.readInt32()
        configuration = try Configuration(from: &reader)
        token = try WindowContainerToken(from: &reader)
        topActivityType = try reader.readInt32()
        pictureInPictureParams = try reader.readPresent(PictureInPictureParams.self)
        if release >= .android13 {
            shouldDockBigOverlays = try reader.readBool()
            launchIntoPipHostTaskId = try reader.readInt32()
        }
        if release >= .android14 { lastParentTaskIdBeforePip = try reader.readInt32() }
        if release >= .android12 { displayCutoutInsets = try reader.readPresent(Rect.self) }
        topActivityInfo = try reader.readPresent(ActivityInfo.self)
        isResizeable = try reader.readBool()
        if release >= .android13 {
            minWidth = try reader.readInt32()
            minHeight = try reader.readInt32()
            defaultMinSize = try reader.readInt32()
        }
        if release >= .android12 {
            launchCookies = try reader.readArray { reader -> LaunchCookie? in
                try reader.readStrongBinder().map(LaunchCookie.init)
            }?.compactMap { $0 } ?? []
            positionInParent = try reader.readPresent(Point.self)
            parentTaskId = try reader.readInt32()
            isFocused = try reader.readBool()
            isVisible = try reader.readBool()
        }
        if release >= .android14 { isVisibleRequested = try reader.readBool() }
        if release >= .android16 { isTopActivityNoDisplay = try reader.readBool() }
        if release >= .android13 { isSleeping = try reader.readBool() }
        if release >= .android12, release < .android15 { topActivityInSizeCompat = try reader.readBool() }
        if release >= .android13, release < .android15 {
            topActivityEligibleForLetterboxEducation = try reader.readBool()
        }
        if release >= .android12 { topActivityLocusId = try reader.readPresent(LocusId.self) }
        if release >= .android13 { displayAreaFeatureId = try reader.readInt32() }
        if release >= .android13, release < .android15 { cameraCompatControlState = try reader.readInt32() }
        if release == .android14 {
            isLetterboxDoubleTapEnabled = try reader.readBool()
            isFromLetterboxDoubleTap = try reader.readBool()
            topActivityLetterboxVerticalPosition = try reader.readInt32()
            topActivityLetterboxHorizontalPosition = try reader.readInt32()
            topActivityLetterboxWidth = try reader.readInt32()
            topActivityLetterboxHeight = try reader.readInt32()
        }
        if release >= .android15 { isTopActivityTransparent = try reader.readBool() }
        if release >= .android16 {
            isActivityStackTransparent = try reader.readBool()
            lastNonFullscreenBounds = try reader.readPresent(Rect.self)
            capturedLink = try reader.readPresent(Uri.self)
            capturedLinkTimestamp = try reader.readInt64()
            requestedVisibleTypes = try reader.readInt32()
            topActivityRequestOpenInBrowserEducationTimestamp = try reader.readInt64()
        }
        if release >= .android15 { appCompatTaskInfo = try reader.readPresent(AppCompatTaskInfo.self) }
        if release >= .android16 { topActivityMainWindowFrame = try reader.readPresent(Rect.self) }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        guard let token else { throw TaskInfoError.missingToken }
        parcel.append(userId)
        if release < .android12 { parcel.append(stackId) }
        parcel.append(taskId)
        if release >= .android16 { parcel.append(effectiveUid) }
        parcel.append(displayId)
        parcel.append(isRunning)
        try parcel.appendPresent(baseIntent)
        for component in [baseActivity, topActivity, origActivity, realActivity] {
            if let component { try component.write(to: &parcel) } else { parcel.appendNullString() }
        }
        parcel.append(numActivities)
        parcel.append(lastActiveTime)
        try parcel.appendPresent(taskDescription)
        if release < .android14 { parcel.append(supportsSplitScreenMultiWindow) }
        if release >= .android12 { parcel.append(supportsMultiWindow) }
        parcel.append(resizeMode)
        try configuration.write(to: &parcel)
        try token.write(to: &parcel)
        parcel.append(topActivityType)
        try parcel.appendPresent(pictureInPictureParams)
        if release >= .android13 {
            parcel.append(shouldDockBigOverlays)
            parcel.append(launchIntoPipHostTaskId)
        }
        if release >= .android14 { parcel.append(lastParentTaskIdBeforePip) }
        if release >= .android12 { try parcel.appendPresent(displayCutoutInsets) }
        try parcel.appendPresent(topActivityInfo)
        parcel.append(isResizeable)
        if release >= .android13 {
            parcel.append(minWidth)
            parcel.append(minHeight)
            parcel.append(defaultMinSize)
        }
        if release >= .android12 {
            parcel.append(Int32(launchCookies.count))
            for cookie in launchCookies { parcel.appendStrongBinder(cookie.binder) }
            try parcel.appendPresent(positionInParent)
            parcel.append(parentTaskId)
            parcel.append(isFocused)
            parcel.append(isVisible)
        }
        if release >= .android14 { parcel.append(isVisibleRequested) }
        if release >= .android16 { parcel.append(isTopActivityNoDisplay) }
        if release >= .android13 { parcel.append(isSleeping) }
        if release >= .android12, release < .android15 { parcel.append(topActivityInSizeCompat) }
        if release >= .android13, release < .android15 { parcel.append(topActivityEligibleForLetterboxEducation) }
        if release >= .android12 { try parcel.appendPresent(topActivityLocusId) }
        if release >= .android13 { parcel.append(displayAreaFeatureId) }
        if release >= .android13, release < .android15 { parcel.append(cameraCompatControlState) }
        if release == .android14 {
            parcel.append(isLetterboxDoubleTapEnabled)
            parcel.append(isFromLetterboxDoubleTap)
            parcel.append(topActivityLetterboxVerticalPosition)
            parcel.append(topActivityLetterboxHorizontalPosition)
            parcel.append(topActivityLetterboxWidth)
            parcel.append(topActivityLetterboxHeight)
        }
        if release >= .android15 { parcel.append(isTopActivityTransparent) }
        if release >= .android16 {
            parcel.append(isActivityStackTransparent)
            try parcel.appendPresent(lastNonFullscreenBounds)
            try parcel.appendPresent(capturedLink)
            parcel.append(capturedLinkTimestamp)
            parcel.append(requestedVisibleTypes)
            parcel.append(topActivityRequestOpenInBrowserEducationTimestamp)
        }
        if release >= .android15 { try parcel.appendPresent(appCompatTaskInfo) }
        if release >= .android16 { try parcel.appendPresent(topActivityMainWindowFrame) }
    }

    /// `ComponentName.readFromParcel`: a null package is no component.
    private static func readComponent(_ reader: inout Parcel.Reader) throws -> ComponentName? {
        var peek = reader
        guard try peek.readString() != nil else {
            reader = peek
            return nil
        }
        return try ComponentName(from: &reader)
    }
}

/// A ``TaskInfo`` that cannot be written.
public enum TaskInfoError: Error, Equatable, Sendable {

    /// The task has no ``TaskInfo/token``, which Java always writes.
    case missingToken
}
