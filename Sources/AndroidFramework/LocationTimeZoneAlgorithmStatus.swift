import Binder

/// `android.app.time.LocationTimeZoneAlgorithmStatus`: whether the time zone
/// is detected from the location, and by whom.
///
/// Matches `LocationTimeZoneAlgorithmStatus.writeToParcel`, unchanged from
/// Android 14, which added it, through 16.
public struct LocationTimeZoneAlgorithmStatus: BinderParcelable, Hashable, Sendable {

    /// `DetectorStatusTypes.DETECTION_ALGORITHM_STATUS_*`: unknown (`0`), not
    /// supported (`1`), not running (`2`) or running (`3`).
    public var status: Int32

    /// `LocationTimeZoneAlgorithmStatus.PROVIDER_STATUS_*`, as the system
    /// sees it.
    public var primaryProviderStatus: Int32

    /// What the provider says of itself, if it has.
    public var primaryProviderReportedStatus: TimeZoneProviderStatus?

    /// `LocationTimeZoneAlgorithmStatus.PROVIDER_STATUS_*`, as the system
    /// sees it.
    public var secondaryProviderStatus: Int32

    /// What the provider says of itself, if it has.
    public var secondaryProviderReportedStatus: TimeZoneProviderStatus?

    public init(
        status: Int32, primaryProviderStatus: Int32,
        primaryProviderReportedStatus: TimeZoneProviderStatus? = nil, secondaryProviderStatus: Int32,
        secondaryProviderReportedStatus: TimeZoneProviderStatus? = nil
    ) {
        self.status = status
        self.primaryProviderStatus = primaryProviderStatus
        self.primaryProviderReportedStatus = primaryProviderReportedStatus
        self.secondaryProviderStatus = secondaryProviderStatus
        self.secondaryProviderReportedStatus = secondaryProviderReportedStatus
    }

    public init(from reader: inout Parcel.Reader) throws {
        status = try reader.readInt32()
        primaryProviderStatus = try reader.readInt32()
        primaryProviderReportedStatus = try reader.readParcelable(TimeZoneProviderStatus.self)
        secondaryProviderStatus = try reader.readInt32()
        secondaryProviderReportedStatus = try reader.readParcelable(TimeZoneProviderStatus.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(status)
        parcel.append(primaryProviderStatus)
        try parcel.appendParcelable(primaryProviderReportedStatus)
        parcel.append(secondaryProviderStatus)
        try parcel.appendParcelable(secondaryProviderReportedStatus)
    }
}
