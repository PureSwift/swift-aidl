import Binder

/// `android.app.time.TimeZoneState`: the time zone, and whether to ask the
/// user to confirm it.
///
/// Matches `TimeZoneState.writeToParcel`, unchanged from Android 14, which
/// added it, through 16.
public struct TimeZoneState: BinderParcelable, Hashable, Sendable {

    /// Such as `"Europe/London"`. Java does not allow nil.
    public var id: String?

    /// The system is not sure that it is right.
    public var userShouldConfirmId: Bool

    public init(id: String?, userShouldConfirmId: Bool) {
        self.id = id
        self.userShouldConfirmId = userShouldConfirmId
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readString8()
        userShouldConfirmId = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(id)
        parcel.append(userShouldConfirmId)
    }
}
