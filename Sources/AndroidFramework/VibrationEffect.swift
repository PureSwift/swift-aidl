import Binder

/// `android.os.VibrationEffect`: a vibration, made of segments or defined by
/// the device vendor.
///
/// Matches `VibrationEffect.writeToParcel` for ``AndroidRelease/current``,
/// from Android 12:
///
/// - Android 12 through 15 write only the composed kind: the segments as a
///   list, then the repeat index.
/// - Android 16 writes a token first: `1` composed, `2` vendor.
///
/// Android 11 had other kinds of vibration, which are not supported: reading
/// or writing one throws.
public enum VibrationEffect: BinderParcelable, Equatable, Sendable {

    /// `VibrationEffect.Composed`: the segments, and the index of the segment
    /// to repeat from, or `-1` to play once.
    case composed(segments: [Segment], repeatIndex: Int32)

    /// `VibrationEffect.VendorEffect`, Android 16 and later.
    case vendor(data: PersistableBundle, effectStrength: Int32, scale: Float, adaptiveScale: Float)

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        guard release >= .android12 else { throw VibrationEffectError.unsupportedBeforeAndroid12 }
        let token = release >= .android16 ? try reader.readInt32() : Self.composedToken
        switch token {
        case Self.composedToken:
            let segments = try reader.readArray { try Segment(from: &$0) } ?? []
            self = .composed(segments: segments, repeatIndex: try reader.readInt32())
        case Self.vendorToken:
            self = .vendor(
                data: try PersistableBundle(from: &reader), effectStrength: try reader.readInt32(),
                scale: try reader.readFloat(), adaptiveScale: try reader.readFloat()
            )
        default:
            throw ParcelError.invalidLength(token)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        guard release >= .android12 else { throw VibrationEffectError.unsupportedBeforeAndroid12 }
        switch self {
        case let .composed(segments, repeatIndex):
            if release >= .android16 { parcel.append(Self.composedToken) }
            parcel.append(Int32(segments.count))
            for segment in segments { try segment.write(to: &parcel) }
            parcel.append(repeatIndex)
        case let .vendor(data, effectStrength, scale, adaptiveScale):
            guard release >= .android16 else { throw VibrationEffectError.vendorEffectBeforeAndroid16 }
            parcel.append(Self.vendorToken)
            try data.write(to: &parcel)
            parcel.append(effectStrength)
            parcel.appendFloat(scale)
            parcel.appendFloat(adaptiveScale)
        }
    }

    /// `PARCEL_TOKEN_COMPOSED`.
    static let composedToken: Int32 = 1

    /// `PARCEL_TOKEN_VENDOR_EFFECT`.
    static let vendorToken: Int32 = 2
}

/// A vibration effect cannot be read or written for the current release.
public enum VibrationEffectError: Error, Equatable, Sendable {

    /// A vendor effect, before Android 16 added them.
    case vendorEffectBeforeAndroid16

    /// A ``VibrationEffect/Segment/pwle(startAmplitude:endAmplitude:startFrequency:endFrequency:duration:)``
    /// or basic one, before Android 16 added them.
    case segmentBeforeAndroid16

    /// Any effect on Android 11, whose effects have another layout.
    case unsupportedBeforeAndroid12
}

// MARK: - Segments

public extension VibrationEffect {

    /// `android.os.vibrator.VibrationEffectSegment`: one piece of a composed
    /// vibration.
    ///
    /// Durations and delays are in milliseconds, and frequencies in hertz,
    /// with `0` for the device's own (on Android 12, frequencies are relative
    /// to it). Written as `Parcel.writeValue` writes the Java subclass, whose
    /// fields start with a token.
    enum Segment: Equatable, Sendable {

        /// `StepSegment`: a constant vibration, with an amplitude from `0` to
        /// `1`, or `-1` for the device's default.
        case step(amplitude: Float, frequency: Float = 0, duration: Int32)

        /// `RampSegment`: a change from one amplitude and frequency to others.
        case ramp(
            startAmplitude: Float, endAmplitude: Float, startFrequency: Float = 0, endFrequency: Float = 0,
            duration: Int32
        )

        /// `PrebakedSegment`: a `VibrationEffect.EFFECT_*` at an
        /// `EFFECT_STRENGTH_*`, and whether to play something else on a device
        /// without it.
        case prebaked(effectId: Int32, fallback: Bool = true, strength: Int32 = 1)

        /// `PrimitiveSegment`: a `Composition.PRIMITIVE_*`, after a delay. The
        /// `Composition.DELAY_TYPE_*` is written from Android 16.
        case primitive(id: Int32, scale: Float = 1, delay: Int32 = 0, delayType: Int32 = 0)

        /// `PwleSegment`: like a ramp. Android 16 and later.
        case pwle(
            startAmplitude: Float, endAmplitude: Float, startFrequency: Float, endFrequency: Float, duration: Int64
        )

        /// `BasicPwleSegment`: a change of intensity and sharpness, each from
        /// `0` to `1`. Android 16 and later.
        case basicPwle(
            startIntensity: Float, endIntensity: Float, startSharpness: Float, endSharpness: Float, duration: Int64
        )

        /// A value of some other class, passed through unchanged. From Android
        /// 13 only, since nothing says how long one is before that.
        case other(Bundle.Value)

        init(from reader: inout Parcel.Reader) throws {
            var value = reader
            guard try value.readInt32() == Bundle.Value.parcelableType else {
                self = .other(try Bundle.Value(from: &reader))
                return
            }
            var end: Int?
            if AndroidRelease.current >= .android13 {
                let length = try value.readInt32()
                guard length >= 0, Int(length) <= value.remaining else { throw ParcelError.invalidLength(length) }
                end = value.offset + Int(length)
            }
            guard let name = try value.readString(), let kind = Kind(className: name) else {
                self = .other(try Bundle.Value(from: &reader))
                return
            }
            self = try Self(kind, from: &value)
            if let end {
                guard value.offset <= end else { throw ParcelError.invalidLength(Int32(end - value.offset)) }
                _ = try value.read(count: end - value.offset)
            }
            reader = value
        }

        func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            guard let kind else {
                if case let .other(value) = self { try value.write(to: &parcel) }
                return
            }
            guard release >= .android16 || !kind.isFromAndroid16 else {
                throw VibrationEffectError.segmentBeforeAndroid16
            }
            var fields = Parcel()
            fields.append(kind.className)
            fields.append(kind.token)
            writeFields(to: &fields)
            parcel.append(Bundle.Value.parcelableType)
            if release >= .android13 { parcel.append(Int32(fields.count)) }
            parcel.appendRaw(fields.bytes)
        }
    }
}

private extension VibrationEffect.Segment {

    enum Kind: String, CaseIterable {
        case prebaked = "PrebakedSegment"
        case primitive = "PrimitiveSegment"
        case step = "StepSegment"
        case ramp = "RampSegment"
        case pwle = "PwleSegment"
        case basicPwle = "BasicPwleSegment"

        init?(className: String) {
            guard let kind = Self.allCases.first(where: { $0.className == className }) else { return nil }
            self = kind
        }

        var className: String { "android.os.vibrator." + rawValue }

        /// `PARCEL_TOKEN_*`.
        var token: Int32 {
            switch self {
            case .prebaked: 1
            case .primitive: 2
            case .step: 3
            case .ramp: 4
            // Java writes the same token for both, and goes by the class.
            case .pwle, .basicPwle: 5
            }
        }

        var isFromAndroid16: Bool { self == .pwle || self == .basicPwle }
    }

    var kind: Kind? {
        switch self {
        case .step: .step
        case .ramp: .ramp
        case .prebaked: .prebaked
        case .primitive: .primitive
        case .pwle: .pwle
        case .basicPwle: .basicPwle
        case .other: nil
        }
    }

    init(_ kind: Kind, from reader: inout Parcel.Reader) throws {
        _ = try reader.readInt32()  // the token, which Java skips too
        switch kind {
        case .step:
            self = .step(
                amplitude: try reader.readFloat(), frequency: try reader.readFloat(), duration: try reader.readInt32()
            )
        case .ramp:
            self = .ramp(
                startAmplitude: try reader.readFloat(), endAmplitude: try reader.readFloat(),
                startFrequency: try reader.readFloat(), endFrequency: try reader.readFloat(),
                duration: try reader.readInt32()
            )
        case .prebaked:
            self = .prebaked(
                effectId: try reader.readInt32(), fallback: try reader.readInt32() != 0,
                strength: try reader.readInt32()
            )
        case .primitive:
            self = .primitive(
                id: try reader.readInt32(), scale: try reader.readFloat(), delay: try reader.readInt32(),
                delayType: AndroidRelease.current >= .android16 ? try reader.readInt32() : 0
            )
        case .pwle:
            self = .pwle(
                startAmplitude: try reader.readFloat(), endAmplitude: try reader.readFloat(),
                startFrequency: try reader.readFloat(), endFrequency: try reader.readFloat(),
                duration: try reader.readInt64()
            )
        case .basicPwle:
            self = .basicPwle(
                startIntensity: try reader.readFloat(), endIntensity: try reader.readFloat(),
                startSharpness: try reader.readFloat(), endSharpness: try reader.readFloat(),
                duration: try reader.readInt64()
            )
        }
    }

    func writeFields(to parcel: inout Parcel) {
        switch self {
        case let .step(amplitude, frequency, duration):
            parcel.appendFloat(amplitude)
            parcel.appendFloat(frequency)
            parcel.append(duration)
        case let .ramp(startAmplitude, endAmplitude, startFrequency, endFrequency, duration):
            for value in [startAmplitude, endAmplitude, startFrequency, endFrequency] { parcel.appendFloat(value) }
            parcel.append(duration)
        case let .prebaked(effectId, fallback, strength):
            parcel.append(effectId)
            parcel.append(Int32(fallback ? 1 : 0))
            parcel.append(strength)
        case let .primitive(id, scale, delay, delayType):
            parcel.append(id)
            parcel.appendFloat(scale)
            parcel.append(delay)
            if AndroidRelease.current >= .android16 { parcel.append(delayType) }
        case let .pwle(first, second, third, fourth, duration),
             let .basicPwle(first, second, third, fourth, duration):
            for value in [first, second, third, fourth] { parcel.appendFloat(value) }
            parcel.append(duration)
        case .other:
            break
        }
    }
}
