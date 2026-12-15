import Binder

/// `android.view.InputMonitor`: a channel that receives every touch on a
/// display, for system gestures.
///
/// Matches `InputMonitor.writeToParcel` for ``AndroidRelease/current``: the
/// channel behind a presence marker and the host, then the surface from
/// Android 14.
public struct InputMonitor: BinderParcelable, Sendable {

    public var inputChannel: InputChannel

    /// The monitor's `IInputMonitorHost`, which can take over a gesture.
    public var host: any IBinder

    /// The layer that receives the touches. Android 14 and later, where Java
    /// refuses a monitor without one.
    public var surface: SurfaceControl?

    public init(inputChannel: InputChannel, host: any IBinder, surface: SurfaceControl?) {
        self.inputChannel = inputChannel
        self.host = host
        self.surface = surface
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let inputChannel = try reader.readPresent(InputChannel.self),
              let host = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
        self.inputChannel = inputChannel
        self.host = host
        surface = AndroidRelease.current >= .android14 ? try reader.readPresent(SurfaceControl.self) : nil
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(inputChannel)
        parcel.appendStrongBinder(host)
        if AndroidRelease.current >= .android14 { try parcel.appendPresent(surface) }
    }
}

extension InputMonitor: Hashable {

    /// Equal when they hold the same host object and their fields match.
    public static func == (lhs: InputMonitor, rhs: InputMonitor) -> Bool {
        lhs.host === rhs.host && lhs.inputChannel == rhs.inputChannel && lhs.surface == rhs.surface
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(host))
        hasher.combine(inputChannel)
        hasher.combine(surface)
    }
}
