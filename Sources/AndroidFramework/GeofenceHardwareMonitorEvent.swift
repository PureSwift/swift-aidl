import Binder

/// `android.hardware.location.GeofenceHardwareMonitorEvent`: a geofence
/// monitoring system became available or unavailable.
///
/// Matches `GeofenceHardwareMonitorEvent.writeToParcel`, unchanged from
/// Android 11 through 16.
public struct GeofenceHardwareMonitorEvent: BinderParcelable, Equatable, Sendable {

    /// `GeofenceHardware.MONITORING_TYPE_*`.
    public var monitoringType: Int32

    /// `GeofenceHardware.MONITOR_*`.
    public var monitoringStatus: Int32

    /// `GeofenceHardware.SOURCE_TECHNOLOGY_*` bits.
    public var sourceTechnologies: Int32

    /// The last known one.
    public var location: Location?

    public init(
        monitoringType: Int32, monitoringStatus: Int32, sourceTechnologies: Int32, location: Location? =
        nil
    ) {
        self.monitoringType = monitoringType
        self.monitoringStatus = monitoringStatus
        self.sourceTechnologies = sourceTechnologies
        self.location = location
    }

    public init(from reader: inout Parcel.Reader) throws {
        monitoringType = try reader.readInt32()
        monitoringStatus = try reader.readInt32()
        sourceTechnologies = try reader.readInt32()
        location = try reader.readParcelable(Location.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(monitoringType)
        parcel.append(monitoringStatus)
        parcel.append(sourceTechnologies)
        try parcel.appendParcelable(location)
    }
}
