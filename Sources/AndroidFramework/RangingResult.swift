import Binder

/// `android.net.wifi.rtt.RangingResult`: how far a Wi-Fi device is.
///
/// Matches `RangingResult.writeToParcel` for ``AndroidRelease/current``: the
/// fields in the order of the properties, with the MAC address and peer
/// behind whether there is one, the location with `writeParcelable`, and the
/// vendor data with `writeList`.
public struct RangingResult: BinderParcelable, Equatable, Sendable {

    /// `STATUS_SUCCESS` (`0`) or `STATUS_FAIL` (`1`).
    public var status: Int32 = 1

    /// Nil when the device is a Wi-Fi Aware peer.
    public var macAddress: MacAddress?

    /// The id of the Wi-Fi Aware `PeerHandle`.
    public var peerHandle: Int32?
    public var distanceMm: Int32 = 0
    public var distanceStdDevMm: Int32 = 0

    /// dBm.
    public var rssi: Int32 = -127
    public var attemptedMeasurements: Int32 = 0
    public var successfulMeasurements: Int32 = 0

    /// The Location Configuration Information as received.
    public var lci: [UInt8]?

    /// The Location Civic Report as received.
    public var lcr: [UInt8]?

    /// What the two reports say. The device may not be telling the truth.
    public var responderLocation: ResponderLocation?

    /// Milliseconds since boot.
    public var rangingTimestampMillis: Int64 = 0

    /// Not written before Android 12.
    public var is80211mcMeasurement = false

    /// Not written before Android 14, like the next. `UNSPECIFIED` is `-1`.
    public var measurementChannelFrequencyMHz: Int32 = -1

    /// `ScanResult.CHANNEL_WIDTH_*`.
    public var measurementBandwidth: Int32 = -1

    /// Not written before Android 15, like those up to ``vendorData``.
    public var is80211azNtbMeasurement = false
    public var minTimeBetweenNtbMeasurementsMicros: Int64 = -1
    public var maxTimeBetweenNtbMeasurementsMicros: Int64 = -1
    public var initiatorTxLtfRepetitions: Int32 = -1
    public var responderTxLtfRepetitions: Int32 = -1
    public var txSpatialStreams: Int32 = -1
    public var rxSpatialStreams: Int32 = -1
    public var vendorData: [OuiKeyedData] = []

    /// Not written before Android 16, like the rest.
    public var isRangingAuthenticated = false
    public var isRangingFrameProtected = false
    public var isSecureHeLtfEnabled = false

    /// How long to wait before trying to authenticate again.
    public var pasnComebackAfterMillis: Int64 = -1

    /// To send when trying again.
    public var pasnComebackCookie: [UInt8]?
    public var secureHeLtfProtocolVersion: Int32 = 0

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        status = try reader.readInt32()
        macAddress = try reader.readPresent(MacAddress.self)
        peerHandle = try reader.readBool() ? try reader.readInt32() : nil
        distanceMm = try reader.readInt32()
        distanceStdDevMm = try reader.readInt32()
        rssi = try reader.readInt32()
        attemptedMeasurements = try reader.readInt32()
        successfulMeasurements = try reader.readInt32()
        lci = try reader.readBytes()
        lcr = try reader.readBytes()
        responderLocation = try reader.readParcelable(ResponderLocation.self)
        rangingTimestampMillis = try reader.readInt64()
        if AndroidRelease.current >= .android12 { is80211mcMeasurement = try reader.readBool() }
        if AndroidRelease.current >= .android14 {
            measurementChannelFrequencyMHz = try reader.readInt32()
            measurementBandwidth = try reader.readInt32()
        }
        if AndroidRelease.current >= .android15 {
            is80211azNtbMeasurement = try reader.readBool()
            minTimeBetweenNtbMeasurementsMicros = try reader.readInt64()
            maxTimeBetweenNtbMeasurementsMicros = try reader.readInt64()
            initiatorTxLtfRepetitions = try reader.readInt32()
            responderTxLtfRepetitions = try reader.readInt32()
            txSpatialStreams = try reader.readInt32()
            rxSpatialStreams = try reader.readInt32()
            vendorData = try reader.readParcelableList(OuiKeyedData.self) ?? []
        }
        if AndroidRelease.current >= .android16 {
            isRangingAuthenticated = try reader.readBool()
            isRangingFrameProtected = try reader.readBool()
            isSecureHeLtfEnabled = try reader.readBool()
            pasnComebackAfterMillis = try reader.readInt64()
            pasnComebackCookie = try reader.readBytes()
            secureHeLtfProtocolVersion = try reader.readInt32()
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(status)
        try parcel.appendPresent(macAddress)
        parcel.append(peerHandle != nil)
        if let peerHandle { parcel.append(peerHandle) }
        parcel.append(distanceMm)
        parcel.append(distanceStdDevMm)
        parcel.append(rssi)
        parcel.append(attemptedMeasurements)
        parcel.append(successfulMeasurements)
        if let lci { parcel.append(bytes: lci) } else { parcel.appendNullBytes() }
        if let lcr { parcel.append(bytes: lcr) } else { parcel.appendNullBytes() }
        try parcel.appendParcelable(responderLocation)
        parcel.append(rangingTimestampMillis)
        if AndroidRelease.current >= .android12 { parcel.append(is80211mcMeasurement) }
        if AndroidRelease.current >= .android14 {
            parcel.append(measurementChannelFrequencyMHz)
            parcel.append(measurementBandwidth)
        }
        if AndroidRelease.current >= .android15 {
            parcel.append(is80211azNtbMeasurement)
            parcel.append(minTimeBetweenNtbMeasurementsMicros)
            parcel.append(maxTimeBetweenNtbMeasurementsMicros)
            parcel.append(initiatorTxLtfRepetitions)
            parcel.append(responderTxLtfRepetitions)
            parcel.append(txSpatialStreams)
            parcel.append(rxSpatialStreams)
            try parcel.appendParcelableList(vendorData)
        }
        if AndroidRelease.current >= .android16 {
            parcel.append(isRangingAuthenticated)
            parcel.append(isRangingFrameProtected)
            parcel.append(isSecureHeLtfEnabled)
            parcel.append(pasnComebackAfterMillis)
            if let pasnComebackCookie { parcel.append(bytes: pasnComebackCookie) } else { parcel.appendNullBytes() }
            parcel.append(secureHeLtfProtocolVersion)
        }
    }
}
