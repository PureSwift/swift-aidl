import Binder

/// `android.view.SurfaceControlViewHost`, as a namespace for its parcelable
/// nested type.
public enum SurfaceControlViewHost {

    /// `SurfaceControlViewHost.SurfacePackage`: a view hierarchy of another
    /// process, to embed in a window.
    ///
    /// Matches `SurfacePackage.writeToParcel` for ``AndroidRelease/current``:
    /// the layer, then the accessibility connection's binder; Android 12 adds
    /// the input token and Android 13 the view host. Android 15 wraps the
    /// input token in an `InputTransferToken`, which is written the same way.
    public struct SurfacePackage: BinderParcelable, Sendable {

        public var surfaceControl: SurfaceControl

        /// The `IAccessibilityEmbeddedConnection`.
        public var accessibilityEmbeddedConnection: (any IBinder)?

        /// Identifies the hierarchy's input channel. Android 12 and later.
        public var inputToken: (any IBinder)?

        /// The `ISurfaceControlViewHost`. Android 13 and later.
        public var remoteInterface: (any IBinder)?

        public init(
            surfaceControl: SurfaceControl, accessibilityEmbeddedConnection: (any IBinder)? = nil,
            inputToken: (any IBinder)? = nil, remoteInterface: (any IBinder)? = nil
        ) {
            self.surfaceControl = surfaceControl
            self.accessibilityEmbeddedConnection = accessibilityEmbeddedConnection
            self.inputToken = inputToken
            self.remoteInterface = remoteInterface
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            surfaceControl = try SurfaceControl(from: &reader)
            accessibilityEmbeddedConnection = try reader.readStrongBinder()
            if release >= .android12 { inputToken = try reader.readStrongBinder() }
            if release >= .android13 { remoteInterface = try reader.readStrongBinder() }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            try surfaceControl.write(to: &parcel)
            parcel.appendStrongBinder(accessibilityEmbeddedConnection)
            if release >= .android12 { parcel.appendStrongBinder(inputToken) }
            if release >= .android13 { parcel.appendStrongBinder(remoteInterface) }
        }
    }
}

extension SurfaceControlViewHost.SurfacePackage: Hashable {

    /// Equal when their layers are equal and they hold the same binder objects.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.surfaceControl == rhs.surfaceControl
            && lhs.accessibilityEmbeddedConnection === rhs.accessibilityEmbeddedConnection
            && lhs.inputToken === rhs.inputToken && lhs.remoteInterface === rhs.remoteInterface
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(surfaceControl)
    }
}
