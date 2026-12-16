import Binder

/// `android.os.storage.StorageVolume`: a place where apps can keep files, for
/// one user.
///
/// Matches `StorageVolume.writeToParcel` for ``AndroidRelease/current``.
public struct StorageVolume: BinderParcelable, Hashable, Sendable {

    public var id: String?
    public var path: String?

    /// The path that only the system can use.
    public var internalPath: String?

    public var description: String?
    public var isPrimary = false
    public var isRemovable = false
    public var isEmulated = false

    /// Android 13 and later.
    public var isExternallyManaged = false

    public var allowsMassStorage = false

    /// In bytes, or `0` for no limit.
    public var maxFileSize: Int64 = 0

    public var owner: UserHandle?

    /// As `StorageManager.convert` writes it: a UUID, or a name such as
    /// `primary_physical`. Android 12 and later.
    public var storageUuid: String?

    /// The file system's own ID.
    public var fsUuid: String?

    /// `Environment.MEDIA_*`, such as `mounted`.
    public var state: String?

    public init(id: String?, path: String?, internalPath: String?, state: String?) {
        self.id = id
        self.path = path
        self.internalPath = internalPath
        self.state = state
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        id = try reader.readString8()
        path = try reader.readString8()
        internalPath = try reader.readString8()
        description = try reader.readString8()
        isPrimary = try reader.readBool()
        isRemovable = try reader.readBool()
        isEmulated = try reader.readBool()
        if release >= .android13 { isExternallyManaged = try reader.readBool() }
        allowsMassStorage = try reader.readBool()
        maxFileSize = try reader.readInt64()
        owner = try reader.readParcelable(UserHandle.self)
        if release >= .android12 { storageUuid = try reader.readBool() ? try reader.readString8() : nil }
        fsUuid = try reader.readString8()
        state = try reader.readString8()
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendString8(id)
        parcel.appendString8(path)
        parcel.appendString8(internalPath)
        parcel.appendString8(description)
        parcel.append(isPrimary)
        parcel.append(isRemovable)
        parcel.append(isEmulated)
        if release >= .android13 { parcel.append(isExternallyManaged) }
        parcel.append(allowsMassStorage)
        parcel.append(maxFileSize)
        try parcel.appendParcelable(owner)
        if release >= .android12 {
            parcel.append(storageUuid != nil)
            if let storageUuid { parcel.appendString8(storageUuid) }
        }
        parcel.appendString8(fsUuid)
        parcel.appendString8(state)
    }
}
