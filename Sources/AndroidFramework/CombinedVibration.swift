import Binder

/// `android.os.CombinedVibration`: vibrations to play on one or more of a
/// device's vibrators.
///
/// Matches `CombinedVibration.writeToParcel`, unchanged from Android 12, which
/// added it, through 16: a token for the kind, then its contents, with each
/// ``VibrationEffect`` in place.
public indirect enum CombinedVibration: BinderParcelable, Equatable, Sendable {

    /// `CombinedVibration.Mono`: the same vibration on every vibrator.
    case mono(VibrationEffect)

    /// `CombinedVibration.Stereo`: a vibration for each vibrator, by its ID.
    case stereo([Int32: VibrationEffect])

    /// `CombinedVibration.Sequential`: one after another.
    case sequential([Step])

    /// One vibration of a sequence.
    public struct Step: Equatable, Sendable {

        /// How long to wait before it, in milliseconds.
        public var delay: Int32

        public var vibration: CombinedVibration

        public init(delay: Int32 = 0, _ vibration: CombinedVibration) {
            self.delay = delay
            self.vibration = vibration
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        let token = try reader.readInt32()
        switch token {
        case Self.monoToken:
            self = .mono(try VibrationEffect(from: &reader))
        case Self.stereoToken:
            var effects = [Int32: VibrationEffect]()
            _ = try reader.readArray {
                let vibrator = try $0.readInt32()
                effects[vibrator] = try VibrationEffect(from: &$0)
            }
            self = .stereo(effects)
        case Self.sequentialToken:
            // Java does not build sequences of sequences, but would read them.
            self = .sequential(try Nesting.deeper(&reader) {
                try $0.readArray { Step(delay: try $0.readInt32(), try CombinedVibration(from: &$0)) } ?? []
            })
        default:
            throw ParcelError.invalidLength(token)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        switch self {
        case let .mono(effect):
            parcel.append(Self.monoToken)
            try effect.write(to: &parcel)
        case let .stereo(effects):
            parcel.append(Self.stereoToken)
            parcel.append(Int32(effects.count))
            for (vibrator, effect) in effects.sorted(by: { $0.key < $1.key }) {
                parcel.append(vibrator)
                try effect.write(to: &parcel)
            }
        case let .sequential(steps):
            parcel.append(Self.sequentialToken)
            parcel.append(Int32(steps.count))
            for step in steps {
                parcel.append(step.delay)
                try step.vibration.write(to: &parcel)
            }
        }
    }

    /// `PARCEL_TOKEN_MONO`.
    private static let monoToken: Int32 = 1

    /// `PARCEL_TOKEN_STEREO`.
    private static let stereoToken: Int32 = 2

    /// `PARCEL_TOKEN_SEQUENTIAL`.
    private static let sequentialToken: Int32 = 3
}
