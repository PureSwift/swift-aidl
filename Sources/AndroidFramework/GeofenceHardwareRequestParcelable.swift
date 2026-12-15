import Binder

/// `android.hardware.location.GeofenceHardwareRequestParcelable`: a circle
/// for the location hardware to watch.
///
/// Matches `GeofenceHardwareRequestParcelable.writeToParcel`, unchanged from
/// Android 11 through 16: the type as an `int32`, the latitude, longitude and
/// radius as `double`s, then the rest as `int32`s.
public struct GeofenceHardwareRequestParcelable: BinderParcelable, Hashable, Sendable {

    /// `GEOFENCE_TYPE_CIRCLE` (`0`), the only one Java accepts.
    public var type: Int32
    public var latitude: Double
    public var longitude: Double

    /// Meters.
    public var radius: Double

    /// `GeofenceHardware.GEOFENCE_ENTERED` (`1`), `GEOFENCE_EXITED` (`2`) or
    /// `GEOFENCE_UNCERTAIN` (`4`).
    public var lastTransition: Int32

    /// The transitions to report, as bits.
    public var monitorTransitions: Int32

    /// Milliseconds before reporting that the state is uncertain.
    public var unknownTimer: Int32

    /// Milliseconds.
    public var notificationResponsiveness: Int32

    /// `GeofenceHardware.SOURCE_TECHNOLOGY_*` bits, such as
    /// `SOURCE_TECHNOLOGY_GNSS` (`1`).
    public var sourceTechnologies: Int32
    public var id: Int32

    public init(
        type: Int32 = 0, latitude: Double, longitude: Double, radius: Double, lastTransition: Int32 = 4,
        monitorTransitions: Int32 = 7, unknownTimer: Int32 = 30_000, notificationResponsiveness: Int32 = 5_000,
        sourceTechnologies: Int32 = 1, id: Int32
    ) {
        self.type = type
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.lastTransition = lastTransition
        self.monitorTransitions = monitorTransitions
        self.unknownTimer = unknownTimer
        self.notificationResponsiveness = notificationResponsiveness
        self.sourceTechnologies = sourceTechnologies
        self.id = id
    }

    public init(from reader: inout Parcel.Reader) throws {
        type = try reader.readInt32()
        latitude = try reader.readDouble()
        longitude = try reader.readDouble()
        radius = try reader.readDouble()
        lastTransition = try reader.readInt32()
        monitorTransitions = try reader.readInt32()
        unknownTimer = try reader.readInt32()
        notificationResponsiveness = try reader.readInt32()
        sourceTechnologies = try reader.readInt32()
        id = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(type)
        parcel.appendDouble(latitude)
        parcel.appendDouble(longitude)
        parcel.appendDouble(radius)
        parcel.append(lastTransition)
        parcel.append(monitorTransitions)
        parcel.append(unknownTimer)
        parcel.append(notificationResponsiveness)
        parcel.append(sourceTechnologies)
        parcel.append(id)
    }
}
