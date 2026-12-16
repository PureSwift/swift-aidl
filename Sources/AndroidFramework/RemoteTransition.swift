import Binder

/// `android.window.RemoteTransition`: another process's animation for windows
/// that open, close or change.
///
/// Matches `RemoteTransition.writeToParcel` for ``AndroidRelease/current``,
/// from Android 12L, which added it: a byte of flags for what is set, the
/// transition, then what is set.
public struct RemoteTransition: BinderParcelable, Sendable {

    /// The `IRemoteTransition` that runs the animation.
    public var transition: any IBinder

    /// The `IApplicationThread` of the process that does, so that the system
    /// can give it priority.
    public var appThread: (any IBinder)?

    /// Android 14 and later.
    public var debugName: String?

    public init(transition: any IBinder, appThread: (any IBinder)? = nil, debugName: String? = nil) {
        self.transition = transition
        self.appThread = appThread
        self.debugName = debugName
    }

    public init(from reader: inout Parcel.Reader) throws {
        let flags = try reader.readInt32()
        guard let transition = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
        self.transition = transition
        if flags & 2 != 0 { appThread = try reader.readStrongBinder() }
        if AndroidRelease.current >= .android14, flags & 4 != 0 { debugName = try reader.readString() }
    }

    public func write(to parcel: inout Parcel) throws {
        let debugName = AndroidRelease.current >= .android14 ? debugName : nil
        parcel.append(Int32((appThread == nil ? 0 : 2) | (debugName == nil ? 0 : 4)))
        parcel.appendStrongBinder(transition)
        if let appThread { parcel.appendStrongBinder(appThread) }
        if let debugName { parcel.append(debugName) }
    }
}

extension RemoteTransition: Equatable {

    /// Equal when they hold the same binder objects and name.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.transition === rhs.transition && lhs.appThread === rhs.appThread && lhs.debugName == rhs.debugName
    }
}
