import Binder

/// `android.window.TaskFragmentOrganizerToken`: the `ITaskFragmentOrganizer`
/// that owns a task fragment. Android 12L added it.
///
/// Matches `TaskFragmentOrganizerToken.writeToParcel`: the organizer's binder.
/// Java reads a null binder as no token; reading one here throws.
public struct TaskFragmentOrganizerToken: BinderParcelable, Hashable, Sendable {

    public var organizer: any IBinder

    public init(organizer: any IBinder) {
        self.organizer = organizer
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let organizer = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
        self.organizer = organizer
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStrongBinder(organizer)
    }

    /// Equal when they hold the same binder object.
    public static func == (lhs: TaskFragmentOrganizerToken, rhs: TaskFragmentOrganizerToken) -> Bool {
        lhs.organizer === rhs.organizer
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(organizer))
    }
}
