import Binder

/// `android.net.wifi.aware.PublishConfig`: a service to publish over Wi-Fi
/// Aware.
///
/// Matches `PublishConfig.writeToParcel` for ``AndroidRelease/current``: the
/// name, info and match filter as byte arrays, then the type, time to live
/// and two flags as `int32`s. Android 13 adds the instant mode, its band and
/// the security config, 14 the pairing config and whether it can be
/// suspended, 15 the vendor data with `writeList`, and 16 the periodic
/// ranging results. `writeParcelable` writes the two configs.
public struct PublishConfig: BinderParcelable, Equatable, Sendable {

    /// UTF-8.
    public var serviceName: [UInt8]?

    /// Anything the publisher and subscriber agree on.
    public var serviceSpecificInfo: [UInt8]?

    /// Each value behind its length, in one byte.
    public var matchFilter: [UInt8]?

    /// `PUBLISH_TYPE_UNSOLICITED` (`0`) or `PUBLISH_TYPE_SOLICITED` (`1`).
    public var publishType: Int32

    /// How long to publish for, or `0` for until it is stopped.
    public var ttlSeconds: Int32
    public var isTerminateNotificationEnabled: Bool
    public var isRangingEnabled: Bool

    /// Not written before Android 13, like the next two.
    public var isInstantCommunicationModeEnabled: Bool

    /// `WifiScanner.WIFI_BAND_24_GHZ` (`1`) or `WIFI_BAND_5_GHZ` (`2`).
    public var instantCommunicationBand: Int32
    public var securityConfig: WifiAwareDataPathSecurityConfig?

    /// Not written before Android 14, like the next.
    public var pairingConfig: AwarePairingConfig?
    public var isSuspendable: Bool

    /// Not written before Android 15.
    public var vendorData: [OuiKeyedData]?

    /// Not written before Android 16.
    public var isPeriodicRangingResultsEnabled: Bool

    public init(
        serviceName: [UInt8]?, serviceSpecificInfo: [UInt8]? = nil, matchFilter: [UInt8]? = nil,
        publishType: Int32 = 0, ttlSeconds: Int32 = 0, isTerminateNotificationEnabled: Bool = true,
        isRangingEnabled: Bool = false, isInstantCommunicationModeEnabled: Bool = false,
        instantCommunicationBand: Int32 = 1, securityConfig: WifiAwareDataPathSecurityConfig? = nil,
        pairingConfig: AwarePairingConfig? = nil, isSuspendable: Bool = false, vendorData: [OuiKeyedData]? = [],
        isPeriodicRangingResultsEnabled: Bool = false
    ) {
        self.serviceName = serviceName
        self.serviceSpecificInfo = serviceSpecificInfo
        self.matchFilter = matchFilter
        self.publishType = publishType
        self.ttlSeconds = ttlSeconds
        self.isTerminateNotificationEnabled = isTerminateNotificationEnabled
        self.isRangingEnabled = isRangingEnabled
        self.isInstantCommunicationModeEnabled = isInstantCommunicationModeEnabled
        self.instantCommunicationBand = instantCommunicationBand
        self.securityConfig = securityConfig
        self.pairingConfig = pairingConfig
        self.isSuspendable = isSuspendable
        self.vendorData = vendorData
        self.isPeriodicRangingResultsEnabled = isPeriodicRangingResultsEnabled
    }

    public init(from reader: inout Parcel.Reader) throws {
        serviceName = try reader.readBytes()
        serviceSpecificInfo = try reader.readBytes()
        matchFilter = try reader.readBytes()
        publishType = try reader.readInt32()
        ttlSeconds = try reader.readInt32()
        isTerminateNotificationEnabled = try reader.readInt32() != 0
        isRangingEnabled = try reader.readInt32() != 0
        isInstantCommunicationModeEnabled = AndroidRelease.current >= .android13 ? try reader.readBool() : false
        instantCommunicationBand = AndroidRelease.current >= .android13 ? try reader.readInt32() : 1
        securityConfig = AndroidRelease.current >= .android13 ? try reader.readParcelable(WifiAwareDataPathSecurityConfig.self) : nil
        pairingConfig = AndroidRelease.current >= .android14 ? try reader.readParcelable(AwarePairingConfig.self) : nil
        isSuspendable = AndroidRelease.current >= .android14 ? try reader.readBool() : false
        vendorData = AndroidRelease.current >= .android15 ? try reader.readParcelableList(OuiKeyedData.self) : []
        isPeriodicRangingResultsEnabled = AndroidRelease.current >= .android16 ? try reader.readBool() : false
    }

    public func write(to parcel: inout Parcel) throws {
        if let serviceName { parcel.append(bytes: serviceName) } else { parcel.appendNullBytes() }
        if let serviceSpecificInfo { parcel.append(bytes: serviceSpecificInfo) } else { parcel.appendNullBytes() }
        if let matchFilter { parcel.append(bytes: matchFilter) } else { parcel.appendNullBytes() }
        parcel.append(publishType)
        parcel.append(ttlSeconds)
        parcel.append(Int32(isTerminateNotificationEnabled ? 1 : 0))
        parcel.append(Int32(isRangingEnabled ? 1 : 0))
        if AndroidRelease.current >= .android13 {
            parcel.append(isInstantCommunicationModeEnabled)
            parcel.append(instantCommunicationBand)
            try parcel.appendParcelable(securityConfig)
        }
        if AndroidRelease.current >= .android14 {
            try parcel.appendParcelable(pairingConfig)
            parcel.append(isSuspendable)
        }
        if AndroidRelease.current >= .android15 { try parcel.appendParcelableList(vendorData) }
        if AndroidRelease.current >= .android16 { parcel.append(isPeriodicRangingResultsEnabled) }
    }
}
