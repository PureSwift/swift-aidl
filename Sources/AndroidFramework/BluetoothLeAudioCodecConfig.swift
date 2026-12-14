import Binder

/// `android.bluetooth.BluetoothLeAudioCodecConfig`: a codec and its settings
/// for LE Audio. Added in Android 13.
///
/// Matches `BluetoothLeAudioCodecConfig.writeToParcel`, unchanged from
/// Android 13 through 16: nine `int32`s, in the order of the properties.
public struct BluetoothLeAudioCodecConfig: BinderParcelable, Hashable, Sendable {

    /// `SOURCE_CODEC_TYPE_*`, such as `SOURCE_CODEC_TYPE_LC3` (`0`).
    public var codecType: Int32
    public var codecPriority: Int32

    /// `SAMPLE_RATE_*` bits, such as `SAMPLE_RATE_48000` (`1 << 7`).
    public var sampleRate: Int32
    public var bitsPerSample: Int32
    public var channelCount: Int32
    public var frameDuration: Int32
    public var octetsPerFrame: Int32
    public var minOctetsPerFrame: Int32
    public var maxOctetsPerFrame: Int32

    public init(
        codecType: Int32, codecPriority: Int32 = 0, sampleRate: Int32 = 0, bitsPerSample: Int32 = 0,
        channelCount: Int32 = 0, frameDuration: Int32 = 0, octetsPerFrame: Int32 = 0,
        minOctetsPerFrame: Int32 = 0, maxOctetsPerFrame: Int32 = 0
    ) {
        self.codecType = codecType
        self.codecPriority = codecPriority
        self.sampleRate = sampleRate
        self.bitsPerSample = bitsPerSample
        self.channelCount = channelCount
        self.frameDuration = frameDuration
        self.octetsPerFrame = octetsPerFrame
        self.minOctetsPerFrame = minOctetsPerFrame
        self.maxOctetsPerFrame = maxOctetsPerFrame
    }

    public init(from reader: inout Parcel.Reader) throws {
        codecType = try reader.readInt32()
        codecPriority = try reader.readInt32()
        sampleRate = try reader.readInt32()
        bitsPerSample = try reader.readInt32()
        channelCount = try reader.readInt32()
        frameDuration = try reader.readInt32()
        octetsPerFrame = try reader.readInt32()
        minOctetsPerFrame = try reader.readInt32()
        maxOctetsPerFrame = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(codecType)
        parcel.append(codecPriority)
        parcel.append(sampleRate)
        parcel.append(bitsPerSample)
        parcel.append(channelCount)
        parcel.append(frameDuration)
        parcel.append(octetsPerFrame)
        parcel.append(minOctetsPerFrame)
        parcel.append(maxOctetsPerFrame)
    }
}
