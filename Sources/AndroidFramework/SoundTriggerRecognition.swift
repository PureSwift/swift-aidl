import Binder

extension SoundTrigger {

    /// `SoundTrigger.ConfidenceLevel`: how sure the engine is, or must be,
    /// that a user spoke. Two `int32`s, unchanged from Android 11 through 16.
    public struct ConfidenceLevel: BinderParcelable, Hashable, Sendable {

        public var userId: Int32

        /// Percent.
        public var confidenceLevel: Int32

        public init(userId: Int32, confidenceLevel: Int32) {
            self.userId = userId
            self.confidenceLevel = confidenceLevel
        }

        public init(from reader: inout Parcel.Reader) throws {
            userId = try reader.readInt32()
            confidenceLevel = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(userId)
            parcel.append(confidenceLevel)
        }
    }

    /// `SoundTrigger.KeyphraseRecognitionExtra`: how to recognize a keyphrase,
    /// or how it was recognized.
    ///
    /// Matches `KeyphraseRecognitionExtra.writeToParcel`, unchanged from
    /// Android 11 through 16: the id, modes and coarse level as `int32`s, then
    /// the levels with `writeTypedArray`.
    public struct KeyphraseRecognitionExtra: BinderParcelable, Hashable, Sendable {

        /// The ``Keyphrase/id``.
        public var id: Int32

        /// `RECOGNITION_MODE_*` bits, such as `RECOGNITION_MODE_VOICE_TRIGGER`
        /// (`1`).
        public var recognitionModes: Int32

        /// The level when no user is identified, in percent.
        public var coarseConfidenceLevel: Int32

        /// The level for each user.
        public var confidenceLevels: [ConfidenceLevel]

        public init(
            id: Int32, recognitionModes: Int32, coarseConfidenceLevel: Int32, confidenceLevels: [ConfidenceLevel] = []
        ) {
            self.id = id
            self.recognitionModes = recognitionModes
            self.coarseConfidenceLevel = coarseConfidenceLevel
            self.confidenceLevels = confidenceLevels
        }

        public init(from reader: inout Parcel.Reader) throws {
            id = try reader.readInt32()
            recognitionModes = try reader.readInt32()
            coarseConfidenceLevel = try reader.readInt32()
            confidenceLevels = try reader.readTypedArray(ConfidenceLevel.self) ?? []
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(id)
            parcel.append(recognitionModes)
            parcel.append(coarseConfidenceLevel)
            try parcel.appendTypedArray(confidenceLevels)
        }
    }

    /// `SoundTrigger.RecognitionConfig`: how to listen for a sound model.
    ///
    /// Matches `RecognitionConfig.writeToParcel` for
    /// ``AndroidRelease/current``: two flags as `int32`s, the keyphrases with
    /// `writeTypedArray`, the data, a blob before Android 16 and a byte array
    /// from it, then the audio capabilities as an `int32`.
    public struct RecognitionConfig: BinderParcelable, Hashable, Sendable {

        /// Whether to capture audio after the recognition.
        public var isCaptureRequested: Bool

        /// Whether to keep listening after the first recognition.
        public var allowsMultipleTriggers: Bool
        public var keyphrases: [KeyphraseRecognitionExtra]

        /// Opaque data for the engine.
        public var data: [UInt8]

        /// `ModuleProperties.AUDIO_CAPABILITY_*` bits.
        public var audioCapabilities: Int32

        public init(
            isCaptureRequested: Bool = false, allowsMultipleTriggers: Bool = false,
            keyphrases: [KeyphraseRecognitionExtra] = [], data: [UInt8] = [], audioCapabilities: Int32 = 0
        ) {
            self.isCaptureRequested = isCaptureRequested
            self.allowsMultipleTriggers = allowsMultipleTriggers
            self.keyphrases = keyphrases
            self.data = data
            self.audioCapabilities = audioCapabilities
        }

        public init(from reader: inout Parcel.Reader) throws {
            isCaptureRequested = try reader.readInt32() != 0
            allowsMultipleTriggers = try reader.readInt32() != 0
            keyphrases = try reader.readTypedArray(KeyphraseRecognitionExtra.self) ?? []
            data = AndroidRelease.current >= .android16 ? try reader.readBytes() ?? [] : try reader.readBlob()
            audioCapabilities = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(Int32(isCaptureRequested ? 1 : 0))
            parcel.append(Int32(allowsMultipleTriggers ? 1 : 0))
            try parcel.appendTypedArray(keyphrases)
            if AndroidRelease.current >= .android16 { parcel.append(bytes: data) } else { parcel.appendBlob(data) }
            parcel.append(audioCapabilities)
        }
    }

    /// `SoundTrigger.RecognitionEvent`: a sound model that was recognized, or
    /// stopped being listened for. The start of a ``GenericRecognitionEvent``
    /// and ``KeyphraseRecognitionEvent``.
    ///
    /// Matches `RecognitionEvent.writeToParcel` for
    /// ``AndroidRelease/current``: the fields in the order of the properties,
    /// with the format behind whether there is one, the flags as `int32`s and
    /// the data as a blob. Android 13 adds ``isRecognitionStillActive``, and
    /// 14 the time and token.
    public struct RecognitionEvent: BinderParcelable, Hashable, Sendable {

        /// The format of the captured audio, as three `int32`s in this order.
        public struct CaptureFormat: BinderParcelable, Hashable, Sendable {

            /// Hz.
            public var sampleRate: Int32

            /// `AudioFormat.ENCODING_*`, such as `ENCODING_PCM_16BIT` (`2`).
            public var encoding: Int32

            /// `AudioFormat.CHANNEL_IN_*` bits, such as `CHANNEL_IN_MONO`
            /// (`16`).
            public var channelMask: Int32

            public init(sampleRate: Int32, encoding: Int32 = 2, channelMask: Int32 = 16) {
                self.sampleRate = sampleRate
                self.encoding = encoding
                self.channelMask = channelMask
            }

            public init(from reader: inout Parcel.Reader) throws {
                sampleRate = try reader.readInt32()
                encoding = try reader.readInt32()
                channelMask = try reader.readInt32()
            }

            public func write(to parcel: inout Parcel) throws {
                parcel.append(sampleRate)
                parcel.append(encoding)
                parcel.append(channelMask)
            }
        }

        /// `RECOGNITION_STATUS_*`, such as `RECOGNITION_STATUS_SUCCESS` (`0`).
        public var status: Int32
        public var soundModelHandle: Int32

        /// Whether the audio can be captured from ``captureSession``.
        public var isCaptureAvailable = false

        /// The audio session to capture from.
        public var captureSession: Int32 = 0

        /// Milliseconds from the end of the trigger to the first sample.
        public var captureDelayMillis: Int32 = 0

        /// Milliseconds captured before the trigger.
        public var capturePreambleMillis: Int32 = 0

        /// Whether ``data`` is the audio of the trigger.
        public var isTriggerInData = false
        public var captureFormat: CaptureFormat?

        /// Opaque data from the engine.
        public var data: [UInt8] = []

        /// Whether the engine is still listening. Not written before Android
        /// 13.
        public var isRecognitionStillActive = false

        /// Milliseconds of elapsed realtime since boot, or `-1` if the event
        /// is not from the hardware. Not written before Android 14, like
        /// ``token``.
        public var halEventReceivedMillis: Int64 = -1

        /// The token given when recognition was started.
        public var token: BinderToken?

        public init(status: Int32, soundModelHandle: Int32) {
            self.status = status
            self.soundModelHandle = soundModelHandle
        }

        public init(from reader: inout Parcel.Reader) throws {
            status = try reader.readInt32()
            soundModelHandle = try reader.readInt32()
            isCaptureAvailable = try reader.readInt32() != 0
            captureSession = try reader.readInt32()
            captureDelayMillis = try reader.readInt32()
            capturePreambleMillis = try reader.readInt32()
            isTriggerInData = try reader.readInt32() != 0
            captureFormat = try reader.readPresent(CaptureFormat.self)
            data = try reader.readBlob()
            if AndroidRelease.current >= .android13 { isRecognitionStillActive = try reader.readBool() }
            if AndroidRelease.current >= .android14 {
                halEventReceivedMillis = try reader.readInt64()
                token = try reader.readToken()
            }
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(status)
            parcel.append(soundModelHandle)
            parcel.append(Int32(isCaptureAvailable ? 1 : 0))
            parcel.append(captureSession)
            parcel.append(captureDelayMillis)
            parcel.append(capturePreambleMillis)
            parcel.append(Int32(isTriggerInData ? 1 : 0))
            try parcel.appendPresent(captureFormat)
            parcel.appendBlob(data)
            if AndroidRelease.current >= .android13 { parcel.append(isRecognitionStillActive) }
            if AndroidRelease.current >= .android14 {
                parcel.append(halEventReceivedMillis)
                parcel.appendToken(token)
            }
        }
    }

    /// `SoundTrigger.GenericRecognitionEvent`: a ``GenericSoundModel`` was
    /// recognized. It is a ``RecognitionEvent`` and nothing else.
    public struct GenericRecognitionEvent: BinderParcelable, Hashable, Sendable {

        public var event: RecognitionEvent

        public init(_ event: RecognitionEvent) {
            self.event = event
        }

        public init(from reader: inout Parcel.Reader) throws {
            event = try RecognitionEvent(from: &reader)
        }

        public func write(to parcel: inout Parcel) throws {
            try event.write(to: &parcel)
        }
    }

    /// `SoundTrigger.KeyphraseRecognitionEvent`: a ``KeyphraseSoundModel`` was
    /// recognized. It is a ``RecognitionEvent``, then the keyphrases with
    /// `writeTypedArray`.
    public struct KeyphraseRecognitionEvent: BinderParcelable, Hashable, Sendable {

        public var event: RecognitionEvent

        /// How each keyphrase was recognized.
        public var keyphraseExtras: [KeyphraseRecognitionExtra]

        public init(_ event: RecognitionEvent, keyphraseExtras: [KeyphraseRecognitionExtra] = []) {
            self.event = event
            self.keyphraseExtras = keyphraseExtras
        }

        public init(from reader: inout Parcel.Reader) throws {
            event = try RecognitionEvent(from: &reader)
            keyphraseExtras = try reader.readTypedArray(KeyphraseRecognitionExtra.self) ?? []
        }

        public func write(to parcel: inout Parcel) throws {
            try event.write(to: &parcel)
            try parcel.appendTypedArray(keyphraseExtras)
        }
    }
}
