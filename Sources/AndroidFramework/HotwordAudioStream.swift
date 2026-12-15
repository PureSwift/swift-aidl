import Binder

/// `android.service.voice.HotwordAudioStream`: the audio a hotword was heard
/// in. Added in Android 14.
///
/// Matches `HotwordAudioStream.writeToParcel`, unchanged from Android 14
/// through 16: `4` when there is a timestamp and `0` otherwise, the
/// ``AudioFormat`` and stream with `writeTypedObject`, the
/// ``AudioTimestamp`` likewise if there is one, the metadata, then the initial
/// audio as a byte array.
///
/// The stream read from a parcel is a descriptor this process owns: close it
/// when done.
public struct HotwordAudioStream: BinderParcelable, Equatable, Sendable {

    /// Java does not allow nil for this or ``audioStream``.
    public var audioFormat: AudioFormat?

    /// Where to read the audio from.
    public var audioStream: ParcelFileDescriptor?
    public var timestamp: AudioTimestamp?
    public var metadata: PersistableBundle

    /// Audio from before the start of the stream.
    public var initialAudio: [UInt8]

    public init(
        audioFormat: AudioFormat?, audioStream: ParcelFileDescriptor?, timestamp: AudioTimestamp? = nil,
        metadata: PersistableBundle = PersistableBundle(), initialAudio: [UInt8] = []
    ) {
        self.audioFormat = audioFormat
        self.audioStream = audioStream
        self.timestamp = timestamp
        self.metadata = metadata
        self.initialAudio = initialAudio
    }

    public init(from reader: inout Parcel.Reader) throws {
        let flags = try reader.readInt32()
        audioFormat = try reader.readPresent(AudioFormat.self)
        audioStream = try reader.readPresent(ParcelFileDescriptor.self)
        timestamp = flags & Self.hasTimestamp != 0 ? try reader.readPresent(AudioTimestamp.self) : nil
        metadata = try reader.readPresent(PersistableBundle.self) ?? PersistableBundle()
        initialAudio = try reader.readBytes() ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(timestamp == nil ? 0 : Self.hasTimestamp)
        try parcel.appendPresent(audioFormat)
        try parcel.appendPresent(audioStream)
        if let timestamp { try parcel.appendPresent(timestamp) }
        try parcel.appendPresent(metadata)
        parcel.append(bytes: initialAudio)
    }

    private static let hasTimestamp: Int32 = 1 << 2
}
