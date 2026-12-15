import Binder

/// `android.net.wifi.rtt.ResponderLocation`: where an access point says it
/// is, from its Location Configuration Information (LCI) and Location Civic
/// Report (LCR).
///
/// Matches `ResponderLocation.writeToParcel`, unchanged from Android 11
/// through 16: the fields in the order of the properties, with the flags as
/// bytes, which take an `int32` each, the BSSIDs with `writeList`, and the
/// address with `writeParcelable`.
public struct ResponderLocation: BinderParcelable, Hashable, Sendable {

    /// Whether either report could be read.
    public var isValid = false

    /// Whether the latitude to the dependent station flag are set, and the
    /// same for the others below.
    public var isLciValid = false
    public var isZValid = false
    public var isUsageValid = true
    public var isBssidListValid = false
    public var isCivicLocationValid = false
    public var isMapImageValid = false

    /// Degrees, like the next three.
    public var latitudeUncertainty: Double = 0
    public var latitude: Double = 0
    public var longitudeUncertainty: Double = 0
    public var longitude: Double = 0

    /// `ALTITUDE_*`, such as `ALTITUDE_METERS` (`1`).
    public var altitudeType: Int32 = 0
    public var altitudeUncertainty: Double = 0
    public var altitude: Double = 0

    /// `DATUM_*`, such as `DATUM_WGS84` (`1`).
    public var datum: Int32 = 0
    public var isRegisteredLocationAgreement = false

    /// Whether it is a dependent station enablement (DSE) location.
    public var isRegisteredLocationDse = false
    public var isDependentStation = false
    public var lciVersion: Int32 = 0

    /// `LOCATION_*`, such as `LOCATION_FIXED` (`0`).
    public var expectedToMove: Int32 = 0
    public var floorNumber: Double = 0
    public var heightAboveFloorMeters: Double = 0
    public var heightAboveFloorUncertaintyMeters: Double = 0

    /// Whether the location may be passed on.
    public var allowsRetransmission = false
    public var retentionExpires = false
    public var hasExtraInfoOnAssociation = false

    /// The BSSIDs of the same access point.
    public var colocatedBssids: [MacAddress] = []
    public var civicLocationCountryCode: String? = ""
    public var civicLocationString: String? = ""
    public var civicLocation: CivicLocation?

    /// `MAP_TYPE_*`, such as `MAP_TYPE_PNG` (`1`).
    public var mapImageType: Int32 = 0

    /// Empty when there is none.
    public var mapImageUri: String? = ""

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        isValid = try reader.readInt32() != 0
        isLciValid = try reader.readInt32() != 0
        isZValid = try reader.readInt32() != 0
        isUsageValid = try reader.readInt32() != 0
        isBssidListValid = try reader.readInt32() != 0
        isCivicLocationValid = try reader.readInt32() != 0
        isMapImageValid = try reader.readInt32() != 0
        latitudeUncertainty = try reader.readDouble()
        latitude = try reader.readDouble()
        longitudeUncertainty = try reader.readDouble()
        longitude = try reader.readDouble()
        altitudeType = try reader.readInt32()
        altitudeUncertainty = try reader.readDouble()
        altitude = try reader.readDouble()
        datum = try reader.readInt32()
        isRegisteredLocationAgreement = try reader.readInt32() != 0
        isRegisteredLocationDse = try reader.readInt32() != 0
        isDependentStation = try reader.readInt32() != 0
        lciVersion = try reader.readInt32()
        expectedToMove = try reader.readInt32()
        floorNumber = try reader.readDouble()
        heightAboveFloorMeters = try reader.readDouble()
        heightAboveFloorUncertaintyMeters = try reader.readDouble()
        allowsRetransmission = try reader.readInt32() != 0
        retentionExpires = try reader.readInt32() != 0
        hasExtraInfoOnAssociation = try reader.readInt32() != 0
        colocatedBssids = try reader.readParcelableList(MacAddress.self) ?? []
        civicLocationCountryCode = try reader.readString()
        civicLocationString = try reader.readString()
        civicLocation = try reader.readParcelable(CivicLocation.self)
        mapImageType = try reader.readInt32()
        mapImageUri = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(isValid ? 1 : 0))
        parcel.append(Int32(isLciValid ? 1 : 0))
        parcel.append(Int32(isZValid ? 1 : 0))
        parcel.append(Int32(isUsageValid ? 1 : 0))
        parcel.append(Int32(isBssidListValid ? 1 : 0))
        parcel.append(Int32(isCivicLocationValid ? 1 : 0))
        parcel.append(Int32(isMapImageValid ? 1 : 0))
        parcel.appendDouble(latitudeUncertainty)
        parcel.appendDouble(latitude)
        parcel.appendDouble(longitudeUncertainty)
        parcel.appendDouble(longitude)
        parcel.append(altitudeType)
        parcel.appendDouble(altitudeUncertainty)
        parcel.appendDouble(altitude)
        parcel.append(datum)
        parcel.append(Int32(isRegisteredLocationAgreement ? 1 : 0))
        parcel.append(Int32(isRegisteredLocationDse ? 1 : 0))
        parcel.append(Int32(isDependentStation ? 1 : 0))
        parcel.append(lciVersion)
        parcel.append(expectedToMove)
        parcel.appendDouble(floorNumber)
        parcel.appendDouble(heightAboveFloorMeters)
        parcel.appendDouble(heightAboveFloorUncertaintyMeters)
        parcel.append(Int32(allowsRetransmission ? 1 : 0))
        parcel.append(Int32(retentionExpires ? 1 : 0))
        parcel.append(Int32(hasExtraInfoOnAssociation ? 1 : 0))
        try parcel.appendParcelableList(colocatedBssids)
        parcel.appendOptionalString(civicLocationCountryCode)
        parcel.appendOptionalString(civicLocationString)
        try parcel.appendParcelable(civicLocation)
        parcel.append(mapImageType)
        parcel.appendOptionalString(mapImageUri)
    }
}
