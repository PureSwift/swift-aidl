import Binder

/// `android.os.Messenger`: a handler in another process to send messages to.
///
/// Matches `Messenger.writeToParcel`, unchanged from Android 11 through 16:
/// the handler's `IMessenger` binder. Java reads a null binder as no
/// messenger; reading one here throws.
public struct Messenger: BinderParcelable, Sendable {

    /// The handler's `IMessenger`.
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

extension Messenger: Hashable {

    /// Equal when they hold the same binder object.
    public static func == (lhs: Messenger, rhs: Messenger) -> Bool {
        lhs.target === rhs.target
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(target))
    }
}
