import Binder

extension SoundTrigger {

    /// `SoundTrigger.ModelParamRange`: the values a sound model parameter can
    /// take.
    ///
    /// Matches `ModelParamRange.writeToParcel`, unchanged from Android 11
    /// through 16: the start and end as `int32`s.
    public struct ModelParamRange: BinderParcelable, Hashable, Sendable {

        public var start: Int32

        /// Included in the range.
        public var end: Int32

        public init(start: Int32, end: Int32) {
            self.start = start
            self.end = end
        }

        public init(from reader: inout Parcel.Reader) throws {
            start = try reader.readInt32()
            end = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(start)
            parcel.append(end)
        }
    }

    /// `SoundTrigger.ModuleProperties`: what a sound trigger engine can do.
    ///
    /// Matches `ModuleProperties.writeToParcel`, unchanged from Android 11
    /// through 16: the fields in the order of the properties, with the UUID as
    /// a Java string and the flags as bytes, which take an `int32` each.
    public struct ModuleProperties: BinderParcelable, Hashable, Sendable {

        public var id: Int32
        public var implementor: String?
        public var description: String?

        /// The id of the engine, which changes with each version.
        public var uuid: ParcelUuid
        public var version: Int32

        /// The architecture that sound models must be built for.
        public var supportedModelArchitecture: String?
        public var maxSoundModels: Int32
        public var maxKeyphrases: Int32

        /// The most users for each keyphrase.
        public var maxUsers: Int32

        /// `RECOGNITION_MODE_*` bits, such as `RECOGNITION_MODE_VOICE_TRIGGER`
        /// (`1`).
        public var recognitionModes: Int32

        /// Whether capture can start without a gap after recognition.
        public var supportsCaptureTransition: Bool

        /// Milliseconds.
        public var maxBufferMillis: Int32

        /// Whether others can capture while detection is active.
        public var supportsConcurrentCapture: Bool
        public var powerConsumptionMilliwatts: Int32

        /// Whether the event carries the audio of the trigger.
        public var returnsTriggerInEvent: Bool

        /// `AUDIO_CAPABILITY_ECHO_CANCELLATION` (`1`) and
        /// `AUDIO_CAPABILITY_NOISE_SUPPRESSION` (`2`) bits.
        public var audioCapabilities: Int32

        public init(
            id: Int32, implementor: String?, description: String?, uuid: ParcelUuid, version: Int32,
            supportedModelArchitecture: String? = "", maxSoundModels: Int32 = 0, maxKeyphrases: Int32 = 0,
            maxUsers: Int32 = 0, recognitionModes: Int32 = 0, supportsCaptureTransition: Bool = false,
            maxBufferMillis: Int32 = 0, supportsConcurrentCapture: Bool = false, powerConsumptionMilliwatts: Int32 = 0,
            returnsTriggerInEvent: Bool = false, audioCapabilities: Int32 = 0
        ) {
            self.id = id
            self.implementor = implementor
            self.description = description
            self.uuid = uuid
            self.version = version
            self.supportedModelArchitecture = supportedModelArchitecture
            self.maxSoundModels = maxSoundModels
            self.maxKeyphrases = maxKeyphrases
            self.maxUsers = maxUsers
            self.recognitionModes = recognitionModes
            self.supportsCaptureTransition = supportsCaptureTransition
            self.maxBufferMillis = maxBufferMillis
            self.supportsConcurrentCapture = supportsConcurrentCapture
            self.powerConsumptionMilliwatts = powerConsumptionMilliwatts
            self.returnsTriggerInEvent = returnsTriggerInEvent
            self.audioCapabilities = audioCapabilities
        }

        public init(from reader: inout Parcel.Reader) throws {
            id = try reader.readInt32()
            implementor = try reader.readString()
            description = try reader.readString()
            uuid = try ParcelUuid(javaString: try reader.readString())
            version = try reader.readInt32()
            supportedModelArchitecture = try reader.readString()
            maxSoundModels = try reader.readInt32()
            maxKeyphrases = try reader.readInt32()
            maxUsers = try reader.readInt32()
            recognitionModes = try reader.readInt32()
            supportsCaptureTransition = try reader.readInt32() != 0
            maxBufferMillis = try reader.readInt32()
            supportsConcurrentCapture = try reader.readInt32() != 0
            powerConsumptionMilliwatts = try reader.readInt32()
            returnsTriggerInEvent = try reader.readInt32() != 0
            audioCapabilities = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(id)
            parcel.appendOptionalString(implementor)
            parcel.appendOptionalString(description)
            parcel.append(uuid.javaString)
            parcel.append(version)
            parcel.appendOptionalString(supportedModelArchitecture)
            parcel.append(maxSoundModels)
            parcel.append(maxKeyphrases)
            parcel.append(maxUsers)
            parcel.append(recognitionModes)
            parcel.append(Int32(supportsCaptureTransition ? 1 : 0))
            parcel.append(maxBufferMillis)
            parcel.append(Int32(supportsConcurrentCapture ? 1 : 0))
            parcel.append(powerConsumptionMilliwatts)
            parcel.append(Int32(returnsTriggerInEvent ? 1 : 0))
            parcel.append(audioCapabilities)
        }
    }
}
