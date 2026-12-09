import Binder

/// `android.content.IntentSender`: a token for sending an intent as another
/// app, the form a ``PendingIntent`` takes when it is handed out to run.
///
/// Matches `IntentSender.writeToParcel`: the `IIntentSender` binder. Java
/// reads a null binder as a null `IntentSender`, so a null one is rejected
/// here; generated bindings handle nullable values with the presence marker
/// before it.
public struct IntentSender: BinderParcelable, Sendable {

    /// The system's `IIntentSender`.
    public var target: any IBinder

    public init(target: any IBinder) {
        self.target = target
    }

    /// The sender for a pending intent; both wrap the same binder.
    public init(_ pendingIntent: PendingIntent) {
        self.init(target: pendingIntent.target)
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let target = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
        self.target = target
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStrongBinder(target)
    }
}

extension IntentSender: Hashable {

    /// Equal when they hold the same binder object.
    public static func == (lhs: IntentSender, rhs: IntentSender) -> Bool {
        lhs.target === rhs.target
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(target))
    }
}
