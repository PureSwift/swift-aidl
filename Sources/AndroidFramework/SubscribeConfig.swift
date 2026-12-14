import Binder

/// `android.net.wifi.aware.SubscribeConfig`: a service to look for over Wi-Fi
/// Aware.
///
/// Matches `SubscribeConfig.writeToParcel` for ``AndroidRelease/current``:
/// the name, info and match filter as byte arrays, then the type, time to
/// live, notification flag, and each distance and whether it is set, as
/// `int32`s. Android 13 adds the instant mode and its band, 14 the pairing
/// config, as `writeParcelable` writes it, and whether it can be suspended,
/// 15 the vendor data with `writeList`, and 16 the periodic ranging settings.
public struct SubscribeConfig: BinderParcelable, Equatable, Sendable {

    /// UTF-8.
    public var serviceName: [UInt8]?

    /// Anything the publisher and subscriber agree on.
    public var serviceSpecificInfo: [UInt8]?

    /// Each value behind its length, in one byte.
    public var matchFilter: [UInt8]?

    /// `SUBSCRIBE_TYPE_PASSIVE` (`0`) or `SUBSCRIBE_TYPE_ACTIVE` (`1`).
    public var subscribeType: Int32

    /// How long to subscribe for, or `0` for until it is stopped.
    public var ttlSeconds: Int32
    public var isTerminateNotificationEnabled: Bool

    /// Java writes `0` and a clear flag for nil.
    public var minDistanceMillimeters: Int32?
    public var maxDistanceMillimeters: Int32?

    /// Not written before Android 13, like the next.
    public var isInstantCommunicationModeEnabled: Bool

    /// `WifiScanner.WIFI_BAND_24_GHZ` (`1`) or `WIFI_BAND_5_GHZ` (`2`).
    public var instantCommunicationBand: Int32

    /// Not written before Android 14, like the next.
    public var pairingConfig: AwarePairingConfig?
    public var isSuspendable: Bool

    /// Not written before Android 15.
    public var vendorData: [OuiKeyedData]?

    /// `PERIODIC_RANGING_INTERVAL_*`, in units of 1,024 microseconds. Not
    /// written before Android 16, like the rest.
    public var periodicRangingInterval: Int32
    public var isPeriodicRangingEnabled: Bool
    public var rttBurstSize: Int32
    public var frequencyMegahertz: Int32
    public var centerFrequency0Megahertz: Int32
    public var centerFrequency1Megahertz: Int32

    /// `ResponderConfig.PREAMBLE_*`, such as `PREAMBLE_HT` (`1`).
    public var preamble: Int32

    /// `ResponderConfig.CHANNEL_WIDTH_*`, such as `CHANNEL_WIDTH_20MHZ`
    /// (`0`).
    public var channelWidth: Int32

    public init(
        serviceName: [UInt8]?, serviceSpecificInfo: [UInt8]? = nil, matchFilter: [UInt8]? = nil,
        subscribeType: Int32 = 0, ttlSeconds: Int32 = 0, isTerminateNotificationEnabled: Bool = true,
        minDistanceMillimeters: Int32? = nil, maxDistanceMillimeters: Int32? = nil,
        isInstantCommunicationModeEnabled: Bool = false, instantCommunicationBand: Int32 = 1,
        pairingConfig: AwarePairingConfig? = nil, isSuspendable: Bool = false, vendorData: [OuiKeyedData]? = [],
        periodicRangingInterval: Int32 = 512, isPeriodicRangingEnabled: Bool = false, rttBurstSize: Int32 = 8,
        frequencyMegahertz: Int32 = 2437, centerFrequency0Megahertz: Int32 = 0,
        centerFrequency1Megahertz: Int32 = 0, preamble: Int32 = 1, channelWidth: Int32 = 0
    ) {
        self.serviceName = serviceName
        self.serviceSpecificInfo = serviceSpecificInfo
        self.matchFilter = matchFilter
        self.subscribeType = subscribeType
        self.ttlSeconds = ttlSeconds
        self.isTerminateNotificationEnabled = isTerminateNotificationEnabled
        self.minDistanceMillimeters = minDistanceMillimeters
        self.maxDistanceMillimeters = maxDistanceMillimeters
        self.isInstantCommunicationModeEnabled = isInstantCommunicationModeEnabled
        self.instantCommunicationBand = instantCommunicationBand
        self.pairingConfig = pairingConfig
        self.isSuspendable = isSuspendable
        self.vendorData = vendorData
        self.periodicRangingInterval = periodicRangingInterval
        self.isPeriodicRangingEnabled = isPeriodicRangingEnabled
        self.rttBurstSize = rttBurstSize
        self.frequencyMegahertz = frequencyMegahertz
        self.centerFrequency0Megahertz = centerFrequency0Megahertz
        self.centerFrequency1Megahertz = centerFrequency1Megahertz
        self.preamble = preamble
        self.channelWidth = channelWidth
    }

    public init(from reader: inout Parcel.Reader) throws {
        serviceName = try reader.readBytes()
        serviceSpecificInfo = try reader.readBytes()
        matchFilter = try reader.readBytes()
        subscribeType = try reader.readInt32()
        ttlSeconds = try reader.readInt32()
        isTerminateNotificationEnabled = try reader.readInt32() != 0
        minDistanceMillimeters = try Self.readDistance(from: &reader)
        maxDistanceMillimeters = try Self.readDistance(from: &reader)
        isInstantCommunicationModeEnabled = AndroidRelease.current >= .android13 ? try reader.readBool() : false
        instantCommunicationBand = AndroidRelease.current >= .android13 ? try reader.readInt32() : 1
        pairingConfig = AndroidRelease.current >= .android14 ? try reader.readParcelable(AwarePairingConfig.self) : nil
        isSuspendable = AndroidRelease.current >= .android14 ? try reader.readBool() : false
        vendorData = AndroidRelease.current >= .android15 ? try reader.readParcelableList(OuiKeyedData.self) : []
        periodicRangingInterval = AndroidRelease.current >= .android16 ? try reader.readInt32() : 512
        isPeriodicRangingEnabled = AndroidRelease.current >= .android16 ? try reader.readBool() : false
        rttBurstSize = AndroidRelease.current >= .android16 ? try reader.readInt32() : 8
        frequencyMegahertz = AndroidRelease.current >= .android16 ? try reader.readInt32() : 2437
        centerFrequency0Megahertz = AndroidRelease.current >= .android16 ? try reader.readInt32() : 0
        centerFrequency1Megahertz = AndroidRelease.current >= .android16 ? try reader.readInt32() : 0
        preamble = AndroidRelease.current >= .android16 ? try reader.readInt32() : 1
        channelWidth = AndroidRelease.current >= .android16 ? try reader.readInt32() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        if let serviceName { parcel.append(bytes: serviceName) } else { parcel.appendNullBytes() }
        if let serviceSpecificInfo { parcel.append(bytes: serviceSpecificInfo) } else { parcel.appendNullBytes() }
        if let matchFilter { parcel.append(bytes: matchFilter) } else { parcel.appendNullBytes() }
        parcel.append(subscribeType)
        parcel.append(ttlSeconds)
        parcel.append(Int32(isTerminateNotificationEnabled ? 1 : 0))
        Self.writeDistance(minDistanceMillimeters, to: &parcel)
        Self.writeDistance(maxDistanceMillimeters, to: &parcel)
        if AndroidRelease.current >= .android13 {
            parcel.append(isInstantCommunicationModeEnabled)
            parcel.append(instantCommunicationBand)
        }
        if AndroidRelease.current >= .android14 {
            try parcel.appendParcelable(pairingConfig)
            parcel.append(isSuspendable)
        }
        if AndroidRelease.current >= .android15 { try parcel.appendParcelableList(vendorData) }
        if AndroidRelease.current >= .android16 {
            parcel.append(periodicRangingInterval)
            parcel.append(isPeriodicRangingEnabled)
            parcel.append(rttBurstSize)
            parcel.append(frequencyMegahertz)
            parcel.append(centerFrequency0Megahertz)
            parcel.append(centerFrequency1Megahertz)
            parcel.append(preamble)
            parcel.append(channelWidth)
        }
    }

    /// A distance, then whether it is set.
    private static func readDistance(from reader: inout Parcel.Reader) throws -> Int32? {
        let distance = try reader.readInt32()
        return try reader.readInt32() != 0 ? distance : nil
    }

    private static func writeDistance(_ distance: Int32?, to parcel: inout Parcel) {
        parcel.append(distance ?? 0)
        parcel.append(Int32(distance == nil ? 0 : 1))
    }
}
