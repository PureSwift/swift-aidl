import Binder

/// `android.view.inputmethod.InputBinding`: the app that a keyboard is bound
/// to.
///
/// Matches `InputBinding.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct InputBinding: BinderParcelable, Sendable {

    /// Names the connection.
    public var connectionToken: (any IBinder)?

    /// The app's UID.
    public var uid: Int32

    /// The app's process ID.
    public var pid: Int32

    public init(connectionToken: (any IBinder)?, uid: Int32, pid: Int32) {
        self.connectionToken = connectionToken
        self.uid = uid
        self.pid = pid
    }

    public init(from reader: inout Parcel.Reader) throws {
        connectionToken = try reader.readStrongBinder()
        uid = try reader.readInt32()
        pid = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStrongBinder(connectionToken)
        parcel.append(uid)
        parcel.append(pid)
    }
}

extension InputBinding: Equatable {

    /// Equal when they hold the same binder object and their other fields match.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.connectionToken === rhs.connectionToken
            && lhs.uid == rhs.uid
            && lhs.pid == rhs.pid
    }
}
