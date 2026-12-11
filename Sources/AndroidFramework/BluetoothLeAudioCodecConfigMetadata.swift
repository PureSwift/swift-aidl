import Binder

/// `android.bluetooth.BluetoothLeAudioCodecConfigMetadata`: the codec
/// configuration of an LE Audio broadcast subgroup or channel. Android 13
/// added it.
///
/// Matches `BluetoothLeAudioCodecConfigMetadata.writeToParcel` for
/// ``AndroidRelease/current``:
///
/// | Android | Changes |
/// |---|---|
/// | 13 | the audio location, then the raw metadata behind its own length |
/// | 14 | adds the sample rate, frame duration and octets per frame |
/// | 16 | the raw metadata becomes a plain byte array |
public struct BluetoothLeAudioCodecConfigMetadata: BinderParcelable, Hashable, Sendable {

    /// `BluetoothLeAudio.AUDIO_LOCATION_*` bits.
    public var audioLocation: Int64

    /// The LTV-encoded codec specific configuration.
    public var rawMetadata: [UInt8]

    /// `SAMPLE_RATE_*`. Android 14 added it, as it did the next two.
    public var sampleRate: Int32 = 0

    /// `FRAME_DURATION_*`.
    public var frameDuration: Int32 = 0
    public var octetsPerFrame: Int32 = 0

    public init(audioLocation: Int64, rawMetadata: [UInt8] = []) {
        self.audioLocation = audioLocation
        self.rawMetadata = rawMetadata
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        let audioLocation = try reader.readInt64()
        let raw = release >= .android16 ? try reader.readBytes() : try reader.readLengthAndBytes()
        self.init(audioLocation: audioLocation, rawMetadata: raw ?? [])
        guard release >= .android14 else { return }
        sampleRate = try reader.readInt32()
        frameDuration = try reader.readInt32()
        octetsPerFrame = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(audioLocation)
        if release >= .android16 { parcel.append(bytes: rawMetadata) } else { parcel.appendLengthAndBytes(rawMetadata) }
        guard release >= .android14 else { return }
        parcel.append(sampleRate)
        parcel.append(frameDuration)
        parcel.append(octetsPerFrame)
    }
}

extension Parcel {

    /// A length, then `writeByteArray`, which writes the length again: how
    /// several Bluetooth parcelables write bytes. `-1` alone for `nil`.
    mutating func appendLengthAndBytes(_ bytes: [UInt8]?) {
        guard let bytes else {
            append(Int32(-1))
            return
        }
        append(Int32(bytes.count))
        append(bytes: bytes)
    }
}

extension Parcel.Reader {

    /// The reverse of ``Parcel/appendLengthAndBytes(_:)``. Java's
    /// `readByteArray(byte[])` throws when the two lengths differ, as this
    /// does.
    mutating func readLengthAndBytes() throws -> [UInt8]? {
        let count = try readInt32()
        guard count != -1 else { return nil }
        let bytes = try readBytes() ?? []
        guard bytes.count == count else { throw ParcelError.invalidLength(count) }
        return bytes
    }
}
