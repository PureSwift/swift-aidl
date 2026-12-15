import Binder

/// `android.media.AudioFormat`: how audio is encoded.
///
/// Matches `AudioFormat.writeToParcel`, unchanged from Android 11 through 16:
/// five `int32`s, which are a bit for each property that is set, then the
/// encoding, sample rate, channel mask and channel index mask, `0` when not
/// set.
public struct AudioFormat: BinderParcelable, Hashable, Sendable {

    /// `AudioFormat.ENCODING_*`, such as `ENCODING_PCM_16BIT` (`2`).
    public var encoding: Int32?

    /// Hz.
    public var sampleRate: Int32?

    /// `AudioFormat.CHANNEL_*` bits, such as `CHANNEL_IN_MONO` (`16`).
    public var channelMask: Int32?

    /// A bit for each channel of the source, by its index.
    public var channelIndexMask: Int32?

    public init(
        encoding: Int32? = nil, sampleRate: Int32? = nil, channelMask: Int32? = nil, channelIndexMask: Int32? = nil
    ) {
        self.encoding = encoding
        self.sampleRate = sampleRate
        self.channelMask = channelMask
        self.channelIndexMask = channelIndexMask
    }

    public init(from reader: inout Parcel.Reader) throws {
        let properties = try reader.readInt32()
        /// The next value, or nil when `bit` of the properties is clear, as Java ignores it.
        func property(_ bit: Int32) throws -> Int32? {
            let value = try reader.readInt32()
            return properties & (1 << bit) != 0 ? value : nil
        }
        encoding = try property(0)
        sampleRate = try property(1)
        channelMask = try property(2)
        channelIndexMask = try property(3)
    }

    public func write(to parcel: inout Parcel) throws {
        let values = [encoding, sampleRate, channelMask, channelIndexMask]
        var properties: Int32 = 0
        for (bit, value) in values.enumerated() where value != nil { properties |= 1 << Int32(bit) }
        parcel.append(properties)
        for value in values { parcel.append(value ?? 0) }
    }
}
