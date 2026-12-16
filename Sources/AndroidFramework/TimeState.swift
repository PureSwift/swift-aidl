import Binder

/// `android.app.time.TimeState`: the time, and whether to ask the user to
/// confirm it.
///
/// Matches `TimeState.writeToParcel`, unchanged from Android 14, which added
/// it, through 16.
public struct TimeState: BinderParcelable, Hashable, Sendable {

    public var unixEpochTime: UnixEpochTime

    /// The system is not sure that it is right.
    public var userShouldConfirmTime: Bool

    public init(unixEpochTime: UnixEpochTime, userShouldConfirmTime: Bool) {
        self.unixEpochTime = unixEpochTime
        self.userShouldConfirmTime = userShouldConfirmTime
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let unixEpochTime = try reader.readParcelable(UnixEpochTime.self) else {
            throw ParcelError.invalidLength(-1)
        }
        self.unixEpochTime = unixEpochTime
        userShouldConfirmTime = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(unixEpochTime)
        parcel.append(userShouldConfirmTime)
    }
}
