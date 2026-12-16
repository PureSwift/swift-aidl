import Binder

/// `android.content.pm.LauncherUserInfo`: what a launcher can know about a
/// user's profile.
///
/// Matches `LauncherUserInfo.writeToParcel` for ``AndroidRelease/current``,
/// from Android 15, which added it. Android 16 adds ``userConfig``.
public struct LauncherUserInfo: BinderParcelable, Equatable, Sendable {

    /// `UserManager.USER_TYPE_*`.
    public var userType: String?

    public var userSerialNumber: Int32

    /// Such as whether the private space is hidden. Android 16 and later.
    public var userConfig: Bundle?

    public init(userType: String, userSerialNumber: Int32, userConfig: Bundle? = nil) {
        self.userType = userType
        self.userSerialNumber = userSerialNumber
        self.userConfig = userConfig
    }

    public init(from reader: inout Parcel.Reader) throws {
        userType = try reader.readString()
        userSerialNumber = try reader.readInt32()
        if AndroidRelease.current >= .android16 { userConfig = try reader.readBundle() }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(userType)
        parcel.append(userSerialNumber)
        if AndroidRelease.current >= .android16 { try parcel.appendBundle(userConfig) }
    }
}
