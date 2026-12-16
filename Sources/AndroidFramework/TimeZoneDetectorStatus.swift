import Binder

/// `android.app.time.TimeZoneDetectorStatus`: whether the time zone is
/// detected, and how.
///
/// Matches `TimeZoneDetectorStatus.writeToParcel`, unchanged from Android 14,
/// which added it, through 16.
public struct TimeZoneDetectorStatus: BinderParcelable, Hashable, Sendable {

    /// `DetectorStatusTypes.DETECTOR_STATUS_*`: unknown (`0`), not supported
    /// (`1`), not running (`2`) or running (`3`).
    public var detectorStatus: Int32

    /// Java does not allow nil.
    public var telephonyTimeZoneAlgorithmStatus: TelephonyTimeZoneAlgorithmStatus?

    /// Java does not allow nil.
    public var locationTimeZoneAlgorithmStatus: LocationTimeZoneAlgorithmStatus?

    public init(
        detectorStatus: Int32, telephonyTimeZoneAlgorithmStatus: TelephonyTimeZoneAlgorithmStatus?,
        locationTimeZoneAlgorithmStatus: LocationTimeZoneAlgorithmStatus?
    ) {
        self.detectorStatus = detectorStatus
        self.telephonyTimeZoneAlgorithmStatus = telephonyTimeZoneAlgorithmStatus
        self.locationTimeZoneAlgorithmStatus = locationTimeZoneAlgorithmStatus
    }

    public init(from reader: inout Parcel.Reader) throws {
        detectorStatus = try reader.readInt32()
        telephonyTimeZoneAlgorithmStatus = try reader.readParcelable(TelephonyTimeZoneAlgorithmStatus.self)
        locationTimeZoneAlgorithmStatus = try reader.readParcelable(LocationTimeZoneAlgorithmStatus.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(detectorStatus)
        try parcel.appendParcelable(telephonyTimeZoneAlgorithmStatus)
        try parcel.appendParcelable(locationTimeZoneAlgorithmStatus)
    }
}
