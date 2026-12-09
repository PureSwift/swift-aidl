import Binder

/// `android.app.PendingIntent`: a token granting another app the right to
/// perform an operation as the app that created it.
///
/// Matches `PendingIntent.writeToParcel`: the `IIntentSender` binder the
/// system created for it. Java reads a null binder as a null `PendingIntent`,
/// so a null one is rejected here; generated bindings handle nullable
/// `PendingIntent` values with the presence marker before it.
public struct PendingIntent: BinderParcelable, Sendable {

    /// The system's `IIntentSender` for this intent.
    public var target: any IBinder

    public init(target: any IBinder) {
        self.target = target
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let target = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
        self.target = target
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStrongBinder(target)
    }
}

extension PendingIntent: Hashable {

    /// Equal when they hold the same binder object.
    public static func == (lhs: PendingIntent, rhs: PendingIntent) -> Bool {
        lhs.target === rhs.target
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(target))
    }
}
