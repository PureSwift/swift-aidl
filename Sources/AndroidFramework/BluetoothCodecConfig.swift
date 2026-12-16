import Binder

/// `android.bluetooth.BluetoothCodecConfig`: how a Bluetooth A2DP codec is
/// set up, or what it can do.
///
/// Matches `BluetoothCodecConfig.writeToParcel`, unchanged from Android 11
/// through 16.
public struct BluetoothCodecConfig: BinderParcelable, Hashable, Sendable {

    /// `SOURCE_CODEC_TYPE_*`.
    public var codecType: Int32

    /// `CODEC_PRIORITY_*`.
    public var codecPriority: Int32 = 0

    /// `SAMPLE_RATE_*` bits.
    public var sampleRate: Int32 = 0

    /// `BITS_PER_SAMPLE_*` bits.
    public var bitsPerSample: Int32 = 0

    /// `CHANNEL_MODE_*` bits.
    public var channelMode: Int32 = 0

    /// What these mean depends on the codec.
    public var codecSpecific1: Int64 = 0

    public var codecSpecific2: Int64 = 0
    public var codecSpecific3: Int64 = 0
    public var codecSpecific4: Int64 = 0

    public init(
        codecType: Int32, codecPriority: Int32 = 0, sampleRate: Int32 = 0, bitsPerSample: Int32 = 0,
        channelMode: Int32 = 0
    ) {
        self.codecType = codecType
        self.codecPriority = codecPriority
        self.sampleRate = sampleRate
        self.bitsPerSample = bitsPerSample
        self.channelMode = channelMode
    }

    public init(from reader: inout Parcel.Reader) throws {
        codecType = try reader.readInt32()
        codecPriority = try reader.readInt32()
        sampleRate = try reader.readInt32()
        bitsPerSample = try reader.readInt32()
        channelMode = try reader.readInt32()
        codecSpecific1 = try reader.readInt64()
        codecSpecific2 = try reader.readInt64()
        codecSpecific3 = try reader.readInt64()
        codecSpecific4 = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(codecType)
        parcel.append(codecPriority)
        parcel.append(sampleRate)
        parcel.append(bitsPerSample)
        parcel.append(channelMode)
        parcel.append(codecSpecific1)
        parcel.append(codecSpecific2)
        parcel.append(codecSpecific3)
        parcel.append(codecSpecific4)
    }
}
