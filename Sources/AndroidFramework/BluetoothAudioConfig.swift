import Binder

/// `android.bluetooth.BluetoothAudioConfig`: the audio that a Bluetooth A2DP
/// source sends.
///
/// Matches `BluetoothAudioConfig.writeToParcel`, unchanged from Android 11
/// through 16.
public struct BluetoothAudioConfig: BinderParcelable, Hashable, Sendable {

    /// In Hz.
    public var sampleRate: Int32

    /// `AudioFormat.CHANNEL_IN_*`.
    public var channelConfig: Int32

    /// `AudioFormat.ENCODING_*`.
    public var audioFormat: Int32

    public init(sampleRate: Int32, channelConfig: Int32, audioFormat: Int32) {
        self.sampleRate = sampleRate
        self.channelConfig = channelConfig
        self.audioFormat = audioFormat
    }

    public init(from reader: inout Parcel.Reader) throws {
        sampleRate = try reader.readInt32()
        channelConfig = try reader.readInt32()
        audioFormat = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(sampleRate)
        parcel.append(channelConfig)
        parcel.append(audioFormat)
    }
}
