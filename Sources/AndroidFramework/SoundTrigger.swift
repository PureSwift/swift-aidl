import Binder

/// `android.hardware.soundtrigger.SoundTrigger`, the namespace for its
/// parcelable types.
public enum SoundTrigger {}

extension SoundTrigger {

    /// `SoundTrigger.GenericSoundModel`: a sound model for a generic sound
    /// trigger, as an app registers it.
    ///
    /// Matches `GenericSoundModel.writeToParcel`, unchanged from Android 11
    /// through 16: the model's UUID as a Java string; the vendor UUID as
    /// `-1` when there is none, otherwise its string's length then the
    /// string; the data as a blob; then the version as an `int32`. The blob
    /// is written in place, which the native reader accepts at any size, and
    /// read in place or from shared memory.
    public struct GenericSoundModel: BinderParcelable, Hashable, Sendable {

        /// The model's id.
        public var uuid: ParcelUuid

        /// The id of the vendor's engine for the model, if any.
        public var vendorUuid: ParcelUuid?

        /// The opaque model data.
        public var data: [UInt8]

        /// The model's version.
        public var version: Int32

        public init(uuid: ParcelUuid, vendorUuid: ParcelUuid? = nil, data: [UInt8], version: Int32 = -1) {
            self.uuid = uuid
            self.vendorUuid = vendorUuid
            self.data = data
            self.version = version
        }

        public init(from reader: inout Parcel.Reader) throws {
            let (uuid, vendorUuid) = try reader.readSoundModelUuids()
            self.init(uuid: uuid, vendorUuid: vendorUuid, data: try reader.readBlob(), version: try reader.readInt32())
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendSoundModelUuids(uuid, vendor: vendorUuid)
            parcel.appendBlob(data)
            parcel.append(version)
        }
    }
}

extension Parcel {

    /// The start of each `SoundTrigger.SoundModel`: its UUID as a Java string,
    /// then the vendor UUID as `-1` when there is none, otherwise its string's
    /// length then the string.
    mutating func appendSoundModelUuids(_ uuid: ParcelUuid, vendor: ParcelUuid?) {
        append(uuid.javaString)
        if let string = vendor?.javaString {
            append(Int32(string.utf16.count))
            append(string)
        } else {
            append(Int32(-1))
        }
    }
}

extension Parcel.Reader {

    /// What ``Parcel/appendSoundModelUuids(_:vendor:)`` writes.
    mutating func readSoundModelUuids() throws -> (uuid: ParcelUuid, vendor: ParcelUuid?) {
        let uuid = try ParcelUuid(javaString: try readString())
        return (uuid, try readInt32() >= 0 ? try ParcelUuid(javaString: try readString()) : nil)
    }
}

/// A UUID string that Java's `UUID.fromString` would not read.
public enum SoundTriggerError: Error, Equatable, Sendable {
    case invalidUUID(String?)
}

extension ParcelUuid {

    /// Java's `UUID.toString`: lowercase hex, grouped 8-4-4-4-12.
    var javaString: String {
        let most = UInt64(bitPattern: mostSignificantBits), least = UInt64(bitPattern: leastSignificantBits)
        func hex(_ value: UInt64, digits: Int) -> String {
            let string = String(value, radix: 16)
            return String(repeating: "0", count: digits - string.count) + string
        }
        return [
            hex(most >> 32, digits: 8), hex(most >> 16 & 0xFFFF, digits: 4), hex(most & 0xFFFF, digits: 4),
            hex(least >> 48, digits: 4), hex(least & 0xFFFF_FFFF_FFFF, digits: 12),
        ].joined(separator: "-")
    }

    /// Java's `UUID.fromString`: five dash-separated groups of hex digits,
    /// each no wider than its place in 8-4-4-4-12.
    init(javaString string: String?) throws {
        guard let string else { throw SoundTriggerError.invalidUUID(nil) }
        let groups = string.split(separator: "-", omittingEmptySubsequences: false)
        let widths = [8, 4, 4, 4, 12]
        guard groups.count == 5 else { throw SoundTriggerError.invalidUUID(string) }
        var values: [UInt64] = []
        for (group, width) in zip(groups, widths) {
            guard (1 ... width).contains(group.count), let value = UInt64(group, radix: 16) else {
                throw SoundTriggerError.invalidUUID(string)
            }
            values.append(value)
        }
        self.init(
            mostSignificantBits: Int64(bitPattern: values[0] << 32 | values[1] << 16 | values[2]),
            leastSignificantBits: Int64(bitPattern: values[3] << 48 | values[4])
        )
    }
}
