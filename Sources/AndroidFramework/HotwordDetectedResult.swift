import Binder

/// `android.service.voice.HotwordDetectedResult`: a hotword that was heard.
/// Added in Android 12.
///
/// Matches `HotwordDetectedResult.writeToParcel` for
/// ``AndroidRelease/current``: an `int32` of bits for
/// ``isHotwordDetectionPersonalized`` and whether there is a media sync event,
/// which Android 15 moves along by one, then the fields in the order of the
/// properties. The event is written with `writeTypedObject` only if there is
/// one, the streams with `writeParcelableList`, and the extras with
/// `writeTypedObject`. Android 14 adds the streams and background audio power,
/// and 15 the speaker.
public struct HotwordDetectedResult: BinderParcelable, Equatable, Sendable {

    /// Whether the hotword was recognized as the voice of an enrolled user.
    public var isHotwordDetectionPersonalized = false

    /// Which speaker said it, or `0` if unknown. Not written before Android
    /// 15.
    public var speakerId: Int32 = 0

    /// `CONFIDENCE_LEVEL_*`, from `CONFIDENCE_LEVEL_NONE` (`0`) to
    /// `CONFIDENCE_LEVEL_VERY_HIGH` (`6`).
    public var confidenceLevel: Int32 = 0

    /// Gives the recording the audio from before it started.
    public var mediaSyncEvent: MediaSyncEvent?

    /// Where the hotword starts in the audio, or `HOTWORD_OFFSET_UNSET`
    /// (`-1`).
    public var hotwordOffsetMillis: Int32 = -1
    public var hotwordDurationMillis: Int32 = 0

    /// The channel with the hotword, or `AUDIO_CHANNEL_UNSET` (`-1`).
    public var audioChannel: Int32 = -1

    /// From `0` to `255`, like ``personalizedScore``.
    public var score: Int32 = 0
    public var personalizedScore: Int32 = 0

    /// Which of the hotwords it was.
    public var hotwordPhraseId: Int32 = 0

    /// Not written before Android 14, like ``backgroundAudioPower``.
    public var audioStreams: [HotwordAudioStream] = []

    /// Anything the detection service adds.
    public var extras = PersistableBundle()

    /// How loud the background is, from `0` to `255`, or
    /// `BACKGROUND_AUDIO_POWER_UNSET` (`-1`).
    public var backgroundAudioPower: Int32 = -1

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        let flags = try reader.readInt32()
        isHotwordDetectionPersonalized = flags & Self.personalizedFlag != 0
        if release >= .android15 { speakerId = try reader.readInt32() }
        confidenceLevel = try reader.readInt32()
        if flags & Self.mediaSyncEventFlag != 0 { mediaSyncEvent = try reader.readPresent(MediaSyncEvent.self) }
        hotwordOffsetMillis = try reader.readInt32()
        hotwordDurationMillis = try reader.readInt32()
        audioChannel = try reader.readInt32()
        score = try reader.readInt32()
        personalizedScore = try reader.readInt32()
        hotwordPhraseId = try reader.readInt32()
        if release >= .android14 { audioStreams = try reader.readParcelableArray(HotwordAudioStream.self) ?? [] }
        extras = try reader.readPresent(PersistableBundle.self) ?? PersistableBundle()
        if release >= .android14 { backgroundAudioPower = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        var flags: Int32 = 0
        if isHotwordDetectionPersonalized { flags |= Self.personalizedFlag }
        if mediaSyncEvent != nil { flags |= Self.mediaSyncEventFlag }
        parcel.append(flags)
        if release >= .android15 { parcel.append(speakerId) }
        parcel.append(confidenceLevel)
        if let mediaSyncEvent { try parcel.appendPresent(mediaSyncEvent) }
        parcel.append(hotwordOffsetMillis)
        parcel.append(hotwordDurationMillis)
        parcel.append(audioChannel)
        parcel.append(score)
        parcel.append(personalizedScore)
        parcel.append(hotwordPhraseId)
        // `writeParcelableList` writes the same as `writeParcelableArray`.
        if release >= .android14 { try parcel.appendParcelableArray(audioStreams) }
        try parcel.appendPresent(extras)
        if release >= .android14 { parcel.append(backgroundAudioPower) }
    }

    private static var mediaSyncEventFlag: Int32 { AndroidRelease.current >= .android15 ? 1 << 2 : 1 << 1 }
    private static var personalizedFlag: Int32 { AndroidRelease.current >= .android15 ? 1 << 6 : 1 << 5 }
}
