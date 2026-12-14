import Binder

/// `android.os.storage.DiskInfo`: a physical disk, such as an SD card.
///
/// Matches `DiskInfo.writeToParcel`, unchanged from Android 11 through 16:
/// the id as a string, the flags as an `int32`, the size as an `int64`, the
/// label as a string, the volume count as an `int32`, then the sysfs path as
/// a string.
public struct DiskInfo: BinderParcelable, Hashable, Sendable {

    public var id: String?

    /// `DiskInfo.FLAG_*` bits, such as `FLAG_SD` (`1 << 2`).
    public var flags: Int32

    /// Bytes.
    public var size: Int64
    public var label: String?
    public var volumeCount: Int32
    public var sysPath: String?

    public init(
        id: String?, flags: Int32, size: Int64 = 0, label: String? = nil, volumeCount: Int32 = 0,
        sysPath: String? = nil
    ) {
        self.id = id
        self.flags = flags
        self.size = size
        self.label = label
        self.volumeCount = volumeCount
        self.sysPath = sysPath
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readString()
        flags = try reader.readInt32()
        size = try reader.readInt64()
        label = try reader.readString()
        volumeCount = try reader.readInt32()
        sysPath = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(id)
        parcel.append(flags)
        parcel.append(size)
        parcel.appendOptionalString(label)
        parcel.append(volumeCount)
        parcel.appendOptionalString(sysPath)
    }
}
