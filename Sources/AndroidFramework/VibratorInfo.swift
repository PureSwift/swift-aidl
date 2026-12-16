import Binder

/// `android.os.VibratorInfo`: what a vibrator can do. A value that is not
/// known is not a number, and so is not equal to itself.
///
/// Matches `VibratorInfo.writeToParcel` for ``AndroidRelease/current``, from
/// Android 12, which added it.
public struct VibratorInfo: BinderParcelable, Hashable, Sendable {

    public var id: Int32

    /// `IVibrator.CAP_*` bits.
    public var capabilities: Int64 = 0

    /// By `VibrationEffect.EFFECT_*`, or `nil` if not known.
    public var supportedEffects: [Int32: Bool]?

    /// By `Braking.*`, or `nil` if not known.
    public var supportedBraking: [Int32: Bool]?

    /// How many milliseconds each `VibrationEffect.Composition.PRIMITIVE_*`
    /// takes.
    public var supportedPrimitives: [Int32: Int32]? = [:]

    public var primitiveDelayMax: Int32 = 0
    public var compositionSizeMax: Int32 = 0
    public var pwlePrimitiveDurationMax: Int32 = 0
    public var pwleSizeMax: Int32 = 0

    /// Not a number if not known.
    public var qFactor: Float = .nan

    public var legacyFrequencyProfile = FrequencyProfileLegacy()

    /// Android 16 and later.
    public var frequencyProfile = FrequencyProfile()

    /// Android 16 and later.
    public var maxEnvelopeEffectSize: Int32 = 0

    /// Android 16 and later.
    public var minEnvelopeEffectControlPointDurationMillis: Int32 = 0

    /// Android 16 and later.
    public var maxEnvelopeEffectControlPointDurationMillis: Int32 = 0

    public init(id: Int32, capabilities: Int64 = 0) {
        self.id = id
        self.capabilities = capabilities
    }

    /// `VibratorInfo.FrequencyProfileLegacy`: how strongly the vibrator can
    /// vibrate at each frequency. Android 13 to 15 call it `FrequencyProfile`,
    /// and Android 12 `FrequencyMapping`.
    ///
    /// Matches its `writeToParcel` for ``AndroidRelease/current``. Android 12 has
    /// the minimum frequency first.
    public struct FrequencyProfileLegacy: BinderParcelable, Hashable, Sendable {

        /// In Hz, as are the others, and not a number if not known.
        public var resonantFrequency: Float = .nan

        public var minFrequency: Float = .nan
        public var frequencyResolution: Float = .nan

        /// Android 12 and 12L only.
        public var suggestedSafeRange: Float = .nan

        /// From the lowest frequency up, one for each step.
        public var maxAmplitudes: [Float]?

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            if AndroidRelease.current >= .android13 {
                resonantFrequency = try reader.readFloat()
                minFrequency = try reader.readFloat()
                frequencyResolution = try reader.readFloat()
            } else {
                minFrequency = try reader.readFloat()
                resonantFrequency = try reader.readFloat()
                frequencyResolution = try reader.readFloat()
                suggestedSafeRange = try reader.readFloat()
            }
            maxAmplitudes = try reader.readFloatArray()
        }

        public func write(to parcel: inout Parcel) throws {
            if AndroidRelease.current >= .android13 {
                parcel.appendFloat(resonantFrequency)
                parcel.appendFloat(minFrequency)
                parcel.appendFloat(frequencyResolution)
            } else {
                parcel.appendFloat(minFrequency)
                parcel.appendFloat(resonantFrequency)
                parcel.appendFloat(frequencyResolution)
                parcel.appendFloat(suggestedSafeRange)
            }
            parcel.appendFloatArray(maxAmplitudes)
        }
    }

    /// `VibratorInfo.FrequencyProfile`: how strongly the vibrator can vibrate at
    /// each frequency.
    ///
    /// Matches `FrequencyProfile.writeToParcel` in Android 16, which added it.
    public struct FrequencyProfile: BinderParcelable, Hashable, Sendable {

        /// In Hz.
        public var resonantFrequency: Float = .nan

        /// In Hz.
        public var frequencies: [Float]?

        /// In Gs, one for each frequency.
        public var outputAccelerations: [Float]?

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            resonantFrequency = try reader.readFloat()
            frequencies = try reader.readFloatArray()
            outputAccelerations = try reader.readFloatArray()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendFloat(resonantFrequency)
            parcel.appendFloatArray(frequencies)
            parcel.appendFloatArray(outputAccelerations)
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        id = try reader.readInt32()
        capabilities = try reader.readInt64()
        supportedEffects = try reader.readSparseBooleanArray()
        supportedBraking = try reader.readSparseBooleanArray()
        supportedPrimitives = try reader.readSparseIntArray()
        primitiveDelayMax = try reader.readInt32()
        compositionSizeMax = try reader.readInt32()
        pwlePrimitiveDurationMax = try reader.readInt32()
        pwleSizeMax = try reader.readInt32()
        qFactor = try reader.readFloat()
        legacyFrequencyProfile = try release >= .android13
            ? FrequencyProfileLegacy(from: &reader)
            : reader.readParcelable(FrequencyProfileLegacy.self) ?? FrequencyProfileLegacy()
        if release >= .android16 {
            frequencyProfile = try FrequencyProfile(from: &reader)
            maxEnvelopeEffectSize = try reader.readInt32()
            minEnvelopeEffectControlPointDurationMillis = try reader.readInt32()
            maxEnvelopeEffectControlPointDurationMillis = try reader.readInt32()
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(id)
        parcel.append(capabilities)
        parcel.appendSparseBooleanArray(supportedEffects)
        parcel.appendSparseBooleanArray(supportedBraking)
        parcel.appendSparseIntArray(supportedPrimitives)
        parcel.append(primitiveDelayMax)
        parcel.append(compositionSizeMax)
        parcel.append(pwlePrimitiveDurationMax)
        parcel.append(pwleSizeMax)
        parcel.appendFloat(qFactor)
        if release >= .android13 {
            try legacyFrequencyProfile.write(to: &parcel)
        } else {
            try parcel.appendParcelable(legacyFrequencyProfile)
        }
        if release >= .android16 {
            try frequencyProfile.write(to: &parcel)
            parcel.append(maxEnvelopeEffectSize)
            parcel.append(minEnvelopeEffectControlPointDurationMillis)
            parcel.append(maxEnvelopeEffectControlPointDurationMillis)
        }
    }
}

extension VibratorInfo.FrequencyProfileLegacy: JavaParcelable {

    /// The name in Android 12 and 12L, the only releases to write it.
    public static var javaClassName: String { "android.os.VibratorInfo$FrequencyMapping" }
}
