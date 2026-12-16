import Binder

/// `android.os.storage.VolumeRecord`: what the system remembers about a
/// volume, even when it is not there.
///
/// Matches `VolumeRecord.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct VolumeRecord: BinderParcelable, Hashable, Sendable {

    /// `VolumeInfo.TYPE_*`.
    public var type: Int32

    public var fsUuid: String?
    public var partGuid: String?
    public var nickname: String?

    /// `USER_FLAG_*` bits.
    public var userFlags: Int32 = 0

    public var createdMillis: Int64 = 0
    public var lastSeenMillis: Int64 = 0
    public var lastTrimMillis: Int64 = 0
    public var lastBenchMillis: Int64 = 0

    public init(type: Int32, fsUuid: String?) {
        self.type = type
        self.fsUuid = fsUuid
    }

    public init(from reader: inout Parcel.Reader) throws {
        type = try reader.readInt32()
        fsUuid = try reader.readString()
        partGuid = try reader.readString()
        nickname = try reader.readString()
        userFlags = try reader.readInt32()
        createdMillis = try reader.readInt64()
        lastSeenMillis = try reader.readInt64()
        lastTrimMillis = try reader.readInt64()
        lastBenchMillis = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(type)
        parcel.appendOptionalString(fsUuid)
        parcel.appendOptionalString(partGuid)
        parcel.appendOptionalString(nickname)
        parcel.append(userFlags)
        parcel.append(createdMillis)
        parcel.append(lastSeenMillis)
        parcel.append(lastTrimMillis)
        parcel.append(lastBenchMillis)
    }
}
