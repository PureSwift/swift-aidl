import Binder

/// `android.service.timezone.TimeZoneProviderStatus`: how well a time zone
/// provider can do its work.
///
/// Matches `TimeZoneProviderStatus.writeToParcel`, unchanged from Android 14,
/// which added it, through 16.
public struct TimeZoneProviderStatus: BinderParcelable, Hashable, Sendable {

    /// `TimeZoneProviderStatus.DEPENDENCY_STATUS_*`.
    public var locationDetectionDependencyStatus: Int32 = 0

    /// The same, for the network.
    public var connectivityDependencyStatus: Int32 = 0

    /// `TimeZoneProviderStatus.OPERATION_STATUS_*`.
    public var timeZoneResolutionOperationStatus: Int32 = 0

    public init(
        locationDetectionDependencyStatus: Int32 = 0, connectivityDependencyStatus: Int32 = 0,
        timeZoneResolutionOperationStatus: Int32 = 0
    ) {
        self.locationDetectionDependencyStatus = locationDetectionDependencyStatus
        self.connectivityDependencyStatus = connectivityDependencyStatus
        self.timeZoneResolutionOperationStatus = timeZoneResolutionOperationStatus
    }

    public init(from reader: inout Parcel.Reader) throws {
        locationDetectionDependencyStatus = try reader.readInt32()
        connectivityDependencyStatus = try reader.readInt32()
        timeZoneResolutionOperationStatus = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(locationDetectionDependencyStatus)
        parcel.append(connectivityDependencyStatus)
        parcel.append(timeZoneResolutionOperationStatus)
    }
}
