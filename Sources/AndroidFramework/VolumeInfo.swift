import Binder

/// `android.os.storage.VolumeInfo`: a storage volume, mounted or not.
///
/// Matches `VolumeInfo.writeToParcel`, unchanged from Android 11 through 16.
public struct VolumeInfo: BinderParcelable, Hashable, Sendable {

    public var id: String?

    /// `TYPE_*`.
    public var type: Int32

    public var disk: DiskInfo?
    public var partGuid: String?

    /// `MOUNT_FLAG_*` bits.
    public var mountFlags: Int32 = 0

    /// Or `-10000` (`UserHandle.USER_NULL`) for none.
    public var mountUserId: Int32 = -10_000

    /// `STATE_*`.
    public var state: Int32 = 0

    public var fsType: String?
    public var fsUuid: String?
    public var fsLabel: String?
    public var path: String?
    public var internalPath: String?

    public init(id: String?, type: Int32, disk: DiskInfo?, partGuid: String?) {
        self.id = id
        self.type = type
        self.disk = disk
        self.partGuid = partGuid
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readString8()
        type = try reader.readInt32()
        disk = try reader.readPresent(DiskInfo.self)
        partGuid = try reader.readString8()
        mountFlags = try reader.readInt32()
        mountUserId = try reader.readInt32()
        state = try reader.readInt32()
        fsType = try reader.readString8()
        fsUuid = try reader.readString8()
        fsLabel = try reader.readString8()
        path = try reader.readString8()
        internalPath = try reader.readString8()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(id)
        parcel.append(type)
        try parcel.appendPresent(disk)
        parcel.appendString8(partGuid)
        parcel.append(mountFlags)
        parcel.append(mountUserId)
        parcel.append(state)
        parcel.appendString8(fsType)
        parcel.appendString8(fsUuid)
        parcel.appendString8(fsLabel)
        parcel.appendString8(path)
        parcel.appendString8(internalPath)
    }
}
