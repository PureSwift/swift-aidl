import Binder

/// `android.content.pm.UserInfo`: a user or profile on the device.
///
/// Matches `UserInfo.writeToParcel`, which is the same from Android 11
/// through 16.
public struct UserInfo: BinderParcelable, Equatable, Sendable {

    /// The user ID, such as `0` for the system user.
    public var id: Int32

    public var name: String?
    public var iconPath: String?

    /// `FLAG_*` bits.
    public var flags: Int32 = 0

    /// The user type, such as `"android.os.usertype.full.SECONDARY"`.
    public var userType: String?

    public var serialNumber: Int32 = 0
    public var creationTime: Int64 = 0
    public var lastLoggedInTime: Int64 = 0
    public var lastLoggedInFingerprint: String?

    /// Whether the user is still being created or removed.
    public var partial = false

    public var preCreated = false

    /// The ID shared by a user and its profiles, or `-10000` for none.
    public var profileGroupId: Int32 = -10000

    public var guestToRemove = false
    public var restrictedProfileParentId: Int32 = -10000
    public var profileBadge: Int32 = 0

    public init(id: Int32, name: String? = nil, flags: Int32 = 0) {
        self.id = id
        self.name = name
        self.flags = flags
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(id: try reader.readInt32())
        name = try reader.readString8()
        iconPath = try reader.readString8()
        flags = try reader.readInt32()
        userType = try reader.readString8()
        serialNumber = try reader.readInt32()
        creationTime = try reader.readInt64()
        lastLoggedInTime = try reader.readInt64()
        lastLoggedInFingerprint = try reader.readString8()
        partial = try reader.readBool()
        preCreated = try reader.readBool()
        profileGroupId = try reader.readInt32()
        guestToRemove = try reader.readBool()
        restrictedProfileParentId = try reader.readInt32()
        profileBadge = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        parcel.appendString8(name)
        parcel.appendString8(iconPath)
        parcel.append(flags)
        parcel.appendString8(userType)
        parcel.append(serialNumber)
        parcel.append(creationTime)
        parcel.append(lastLoggedInTime)
        parcel.appendString8(lastLoggedInFingerprint)
        parcel.append(partial)
        parcel.append(preCreated)
        parcel.append(profileGroupId)
        parcel.append(guestToRemove)
        parcel.append(restrictedProfileParentId)
        parcel.append(profileBadge)
    }
}
