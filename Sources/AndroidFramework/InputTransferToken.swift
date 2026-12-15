import Binder

/// `android.window.InputTransferToken`: identifies a window's input channel,
/// to hand a touch gesture from one window to another. Android 15 added it.
///
/// Matches the native `InputTransferToken::writeToParcel`: the token's binder.
public struct InputTransferToken: BinderParcelable, Hashable, Sendable {

    public var token: any IBinder

    public init(token: any IBinder) {
        self.token = token
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let token = try reader.readStrongBinder() else { throw ParcelError.invalidLength(-1) }
        self.token = token
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStrongBinder(token)
    }

    /// Equal when they hold the same binder object.
    public static func == (lhs: InputTransferToken, rhs: InputTransferToken) -> Bool {
        lhs.token === rhs.token
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(token))
    }
}
