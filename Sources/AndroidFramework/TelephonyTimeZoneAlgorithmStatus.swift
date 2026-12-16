import Binder

/// `android.app.time.TelephonyTimeZoneAlgorithmStatus`: whether the time zone
/// is detected from the mobile network.
///
/// Matches `TelephonyTimeZoneAlgorithmStatus.writeToParcel`, unchanged from
/// Android 14, which added it, through 16.
public struct TelephonyTimeZoneAlgorithmStatus: BinderParcelable, Hashable, Sendable {

    /// `DetectorStatusTypes.DETECTION_ALGORITHM_STATUS_*`: unknown (`0`), not
    /// supported (`1`), not running (`2`) or running (`3`).
    public var algorithmStatus: Int32

    public init(algorithmStatus: Int32) {
        self.algorithmStatus = algorithmStatus
    }

    public init(from reader: inout Parcel.Reader) throws {
        algorithmStatus = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(algorithmStatus)
    }
}
