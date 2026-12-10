import Binder

/// `android.window.WindowContainerToken`: the system's handle for a window
/// container, such as a task.
///
/// Matches `WindowContainerToken.writeToParcel`: the binder of the system's
/// `IWindowContainerToken`.
public struct WindowContainerToken: BinderParcelable, Sendable {

    public var binder: any IBinder

    public init(binder: any IBinder) {
        self.binder = binder
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let binder = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
        self.binder = binder
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStrongBinder(binder)
    }
}

extension WindowContainerToken: Hashable {

    /// Equal when they hold the same binder object.
    public static func == (lhs: WindowContainerToken, rhs: WindowContainerToken) -> Bool {
        lhs.binder === rhs.binder
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(binder))
    }
}
