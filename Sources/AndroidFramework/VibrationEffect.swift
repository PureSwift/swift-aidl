import Binder

/// `android.os.VibrationEffect`: a vibration, made of segments or defined by
/// the device vendor.
///
/// Matches `VibrationEffect.writeToParcel` from Android 15, where notification
/// channels started carrying it:
///
/// - Android 15 writes only the composed kind: the segments as a list, then
///   the repeat index.
/// - Android 16 writes a token first: `1` composed, `2` vendor.
///
/// The segments (`StepSegment`, `RampSegment`, `PrimitiveSegment` and others)
/// are kept as the length-prefixed values Java's `writeList` writes them as,
/// so they are passed through unchanged.
public enum VibrationEffect: BinderParcelable, Equatable, Sendable {

    /// `VibrationEffect.Composed`: the segments, and the index of the segment
    /// to repeat from, or `-1` to play once.
    case composed(segments: [Bundle.Value], repeatIndex: Int32)

    /// `VibrationEffect.VendorEffect`, Android 16 and later.
    case vendor(data: PersistableBundle, effectStrength: Int32, scale: Float, adaptiveScale: Float)

    public init(from reader: inout Parcel.Reader) throws {
        let token = AndroidRelease.current >= .android16 ? try reader.readInt32() : Self.composedToken
        switch token {
        case Self.composedToken:
            let segments = try reader.readArray { try Bundle.Value(from: &$0) } ?? []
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
        let tokens = AndroidRelease.current >= .android16
        switch self {
        case let .composed(segments, repeatIndex):
            if tokens { parcel.append(Self.composedToken) }
            parcel.append(Int32(segments.count))
            for segment in segments { try segment.write(to: &parcel) }
            parcel.append(repeatIndex)
        case let .vendor(data, effectStrength, scale, adaptiveScale):
            guard tokens else { throw VibrationEffectError.vendorEffectBeforeAndroid16 }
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

/// A vendor vibration effect was written for a release before Android 16,
/// which has no way to encode one.
public enum VibrationEffectError: Error, Equatable, Sendable {
    case vendorEffectBeforeAndroid16
}
