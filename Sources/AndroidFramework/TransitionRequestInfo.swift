import Binder

/// `android.window.TransitionRequestInfo`: why windows are about to change,
/// for whoever is to animate it.
///
/// Matches `TransitionRequestInfo.writeToParcel` for
/// ``AndroidRelease/current``: a byte of flags for what is set, the type, then
/// what is set.
///
/// | Release | Change |
/// |---|---|
/// | 12 | the type, task and remote transition, which is only its binder |
/// | 12L | a whole ``RemoteTransition`` |
/// | 13 | ``displayChange`` added |
/// | 15 | ``flags``, ``debugId`` and the task of ``pipChange`` added |
/// | 16 | the task fragment of ``pipChange`` added |
public struct TransitionRequestInfo: BinderParcelable, Equatable, Sendable {

    /// `WindowManager.TRANSIT_*`.
    public var type: Int32

    /// The task that caused this.
    public var triggerTask: ActivityManager.RunningTaskInfo?

    /// What goes into picture-in-picture. Android 15 and later.
    public var pipChange: PipChange?

    /// The animation that the app asked for.
    public var remoteTransition: RemoteTransition?

    /// Android 13 and later.
    public var displayChange: DisplayChange?

    /// `WindowManager.TRANSIT_FLAG_*`. Android 15 and later.
    public var flags: Int32 = 0

    /// Android 15 and later.
    public var debugId: Int32 = -1

    /// `TransitionRequestInfo.PipChange`.
    public struct PipChange: BinderParcelable, Equatable, Sendable {

        /// Android 16 and later, where Java refuses null.
        public var taskFragmentToken: WindowContainerToken?
        public var taskInfo: ActivityManager.RunningTaskInfo

        public init(taskFragmentToken: WindowContainerToken?, taskInfo: ActivityManager.RunningTaskInfo) {
            self.taskFragmentToken = taskFragmentToken
            self.taskInfo = taskInfo
        }

        public init(from reader: inout Parcel.Reader) throws {
            if AndroidRelease.current >= .android16 {
                taskFragmentToken = try reader.readPresent(WindowContainerToken.self)
                guard let taskInfo = try reader.readPresent(ActivityManager.RunningTaskInfo.self) else {
                    throw ParcelError.invalidLength(-1)
                }
                self.taskInfo = taskInfo
            } else {
                taskInfo = try ActivityManager.RunningTaskInfo(from: &reader)
            }
        }

        public func write(to parcel: inout Parcel) throws {
            if AndroidRelease.current >= .android16 {
                try parcel.appendPresent(taskFragmentToken)
                try parcel.appendPresent(taskInfo)
            } else {
                try taskInfo.write(to: &parcel)
            }
        }
    }

    /// `TransitionRequestInfo.DisplayChange`: a display that turns or changes
    /// its size.
    public struct DisplayChange: BinderParcelable, Hashable, Sendable {

        public var displayId: Int32

        /// `nil` when the size stays.
        public var startBounds: Rect?
        public var endBounds: Rect?

        /// `Surface.ROTATION_*`, or `-1` when it does not turn.
        public var startRotation: Int32 = -1
        public var endRotation: Int32 = -1

        /// It is another display, such as the other one of a foldable.
        public var isPhysicalDisplayChanged = false

        public init(displayId: Int32) {
            self.displayId = displayId
        }

        public init(from reader: inout Parcel.Reader) throws {
            let flags = try reader.readInt32()
            isPhysicalDisplayChanged = flags & 0x20 != 0
            displayId = try reader.readInt32()
            if flags & 2 != 0 { startBounds = try reader.readPresent(Rect.self) }
            if flags & 4 != 0 { endBounds = try reader.readPresent(Rect.self) }
            startRotation = try reader.readInt32()
            endRotation = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            var flags: Int32 = isPhysicalDisplayChanged ? 0x20 : 0
            if startBounds != nil { flags |= 2 }
            if endBounds != nil { flags |= 4 }
            parcel.append(flags)
            parcel.append(displayId)
            if let startBounds { try parcel.appendPresent(startBounds) }
            if let endBounds { try parcel.appendPresent(endBounds) }
            parcel.append(startRotation)
            parcel.append(endRotation)
        }
    }

    public init(type: Int32, triggerTask: ActivityManager.RunningTaskInfo? = nil) {
        self.type = type
        self.triggerTask = triggerTask
    }

    /// The bits for the picture-in-picture, remote and display parts, or `0`
    /// for what the release does not have.
    private static func bits(_ release: AndroidRelease) -> (pip: Int32, remote: Int32, display: Int32) {
        if release >= .android15 { return (4, 8, 0x10) }
        return (0, 4, release >= .android13 ? 8 : 0)
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current, bits = Self.bits(release)
        let present = try reader.readInt32()
        type = try reader.readInt32()
        if present & 2 != 0 { triggerTask = try reader.readPresent(ActivityManager.RunningTaskInfo.self) }
        if present & bits.pip != 0 { pipChange = try reader.readPresent(PipChange.self) }
        if present & bits.remote != 0 {
            if release >= .android12L {
                remoteTransition = try reader.readPresent(RemoteTransition.self)
            } else {
                remoteTransition = try reader.readStrongBinder().map { RemoteTransition(transition: $0) }
            }
        }
        if present & bits.display != 0 { displayChange = try reader.readPresent(DisplayChange.self) }
        if release >= .android15 {
            flags = try reader.readInt32()
            debugId = try reader.readInt32()
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current, bits = Self.bits(release)
        var present: Int32 = triggerTask == nil ? 0 : 2
        if pipChange != nil { present |= bits.pip }
        if remoteTransition != nil { present |= bits.remote }
        if displayChange != nil { present |= bits.display }
        parcel.append(present)
        parcel.append(type)
        if let triggerTask { try parcel.appendPresent(triggerTask) }
        if let pipChange, bits.pip != 0 { try parcel.appendPresent(pipChange) }
        if let remoteTransition {
            if release >= .android12L {
                try parcel.appendPresent(remoteTransition)
            } else {
                parcel.appendStrongBinder(remoteTransition.transition)
            }
        }
        if let displayChange, bits.display != 0 { try parcel.appendPresent(displayChange) }
        if release >= .android15 {
            parcel.append(flags)
            parcel.append(debugId)
        }
    }
}
