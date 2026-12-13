import Binder

/// `android.service.voice.HotwordRejectedResult`: a hotword detector's
/// decision that it did not hear the hotword. Added in Android 12.
///
/// Matches `HotwordRejectedResult.writeToParcel`, unchanged from Android 12
/// through 16: the confidence level as an `int32`.
public struct HotwordRejectedResult: BinderParcelable, Hashable, Sendable {

    /// `CONFIDENCE_LEVEL_*`, from `CONFIDENCE_LEVEL_NONE` (`0`) to
    /// `CONFIDENCE_LEVEL_HIGH` (`3`), or `CONFIDENCE_LEVEL_VERY_HIGH` (`4`)
    /// where it exists.
    public var confidenceLevel: Int32

    public init(confidenceLevel: Int32 = 0) {
        self.confidenceLevel = confidenceLevel
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(confidenceLevel: try reader.readInt32())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(confidenceLevel)
    }
}
