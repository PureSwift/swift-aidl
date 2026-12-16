import Binder

/// `android.net.wifi.WifiUsabilityStatsEntry`: how well Wi-Fi was working at
/// one time.
///
/// Matches `WifiUsabilityStatsEntry.writeToParcel` for
/// ``AndroidRelease/current``. Android 12, 14 and 16 add fields, some of them
/// among the others and in the nested types.
public struct WifiUsabilityStatsEntry: BinderParcelable, Hashable, Sendable {

    /// Since boot, as are the totals.
    public var timestampMillis: Int64 = 0

    public var rssi: Int32 = 0
    public var linkSpeedMbps: Int32 = 0
    public var txSuccess: Int64 = 0
    public var txRetries: Int64 = 0
    public var txBad: Int64 = 0
    public var rxSuccess: Int64 = 0
    public var radioOnMillis: Int64 = 0
    public var radioTxMillis: Int64 = 0
    public var radioRxMillis: Int64 = 0
    public var scanMillis: Int64 = 0
    public var nanScanMillis: Int64 = 0
    public var backgroundScanMillis: Int64 = 0
    public var roamScanMillis: Int64 = 0
    public var pnoScanMillis: Int64 = 0
    public var hotspot2ScanMillis: Int64 = 0

    /// On the frequency in use, as is the next.
    public var ccaBusyMillis: Int64 = 0

    public var radioOnFrequencyMillis: Int64 = 0
    public var beaconRx: Int64 = 0

    /// `PROBE_STATUS_*`, of the last probe, as are the next two.
    public var probeStatus: Int32 = 0

    public var probeElapsedMillis: Int32 = 0
    public var probeMcsRate: Int32 = 0
    public var rxLinkSpeedMbps: Int32 = 0

    /// Android 12 and later.
    public var timeSliceDutyCyclePercent: Int32 = 0

    /// For each access category. Android 12 and later.
    public var contentionTimeStats: [ContentionTimeStats]?

    /// Android 12 and later.
    public var rateStats: [RateStats]?

    /// Android 12 and later.
    public var radioStats: [RadioStats]?

    /// Android 12 and later.
    public var channelUtilizationRatio: Int32 = 0

    /// Android 12 and later.
    public var isThroughputSufficient = false

    /// Android 12 and later.
    public var isWifiScoringEnabled = false

    /// Android 12 and later.
    public var isCellularDataAvailable = false

    /// `TelephonyManager.NETWORK_TYPE_*`.
    public var cellularDataNetworkType: Int32 = 0

    public var cellularSignalStrengthDbm: Int32 = 0
    public var cellularSignalStrengthDb: Int32 = 0
    public var isSameRegisteredCell = false

    /// By link ID. Android 14 and later.
    public var linkStats: [Int32: LinkStats]?

    /// Android 16 and later.
    public var linkCount: Int32 = 0

    /// Android 16 and later.
    public var mloMode: Int32 = 0

    /// Android 16 and later.
    public var txBytes: Int64 = 0

    /// Android 16 and later.
    public var rxBytes: Int64 = 0

    /// Android 16 and later.
    public var badLabelEventCount: Int32 = 0

    /// Android 16 and later.
    public var frameworkState: Int32 = 0

    /// Android 16 and later.
    public var isNetworkCapabilitiesDownstreamSufficient: Int32 = 0

    /// Android 16 and later.
    public var isNetworkCapabilitiesUpstreamSufficient: Int32 = 0

    /// Android 16 and later.
    public var isThroughputPredictorDownstreamSufficient: Int32 = 0

    /// Android 16 and later.
    public var isThroughputPredictorUpstreamSufficient: Int32 = 0

    /// Android 16 and later.
    public var isBluetoothConnected = false

    /// Android 16 and later.
    public var uwbAdapterState: Int32 = 0

    /// Android 16 and later.
    public var isLowLatencyActivated = false

    /// Android 16 and later.
    public var maxSupportedTxLinkSpeedMbps: Int32 = 0

    /// Android 16 and later.
    public var maxSupportedRxLinkSpeedMbps: Int32 = 0

    /// Android 16 and later.
    public var voipMode: Int32 = 0

    /// Android 16 and later.
    public var threadDeviceRole: Int32 = 0

    /// Android 16 and later.
    public var dataStallStatus: Int32 = 0

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        timestampMillis = try reader.readInt64()
        rssi = try reader.readInt32()
        linkSpeedMbps = try reader.readInt32()
        txSuccess = try reader.readInt64()
        txRetries = try reader.readInt64()
        txBad = try reader.readInt64()
        rxSuccess = try reader.readInt64()
        radioOnMillis = try reader.readInt64()
        radioTxMillis = try reader.readInt64()
        radioRxMillis = try reader.readInt64()
        scanMillis = try reader.readInt64()
        nanScanMillis = try reader.readInt64()
        backgroundScanMillis = try reader.readInt64()
        roamScanMillis = try reader.readInt64()
        pnoScanMillis = try reader.readInt64()
        hotspot2ScanMillis = try reader.readInt64()
        ccaBusyMillis = try reader.readInt64()
        radioOnFrequencyMillis = try reader.readInt64()
        beaconRx = try reader.readInt64()
        probeStatus = try reader.readInt32()
        probeElapsedMillis = try reader.readInt32()
        probeMcsRate = try reader.readInt32()
        rxLinkSpeedMbps = try reader.readInt32()
        if release >= .android12 {
            timeSliceDutyCyclePercent = try reader.readInt32()
            contentionTimeStats = try reader.readTypedArray(ContentionTimeStats.self)
            rateStats = try reader.readTypedArray(RateStats.self)
            radioStats = try reader.readTypedArray(RadioStats.self)
            channelUtilizationRatio = try reader.readInt32()
            isThroughputSufficient = try reader.readBool()
            isWifiScoringEnabled = try reader.readBool()
            isCellularDataAvailable = try reader.readBool()
        }
        cellularDataNetworkType = try reader.readInt32()
        cellularSignalStrengthDbm = try reader.readInt32()
        cellularSignalStrengthDb = try reader.readInt32()
        isSameRegisteredCell = try reader.readBool()
        if release >= .android14 { linkStats = try Self.readLinkStats(from: &reader) }
        if release >= .android16 {
            linkCount = try reader.readInt32()
            mloMode = try reader.readInt32()
            txBytes = try reader.readInt64()
            rxBytes = try reader.readInt64()
            badLabelEventCount = try reader.readInt32()
            frameworkState = try reader.readInt32()
            isNetworkCapabilitiesDownstreamSufficient = try reader.readInt32()
            isNetworkCapabilitiesUpstreamSufficient = try reader.readInt32()
            isThroughputPredictorDownstreamSufficient = try reader.readInt32()
            isThroughputPredictorUpstreamSufficient = try reader.readInt32()
            isBluetoothConnected = try reader.readBool()
            uwbAdapterState = try reader.readInt32()
            isLowLatencyActivated = try reader.readBool()
            maxSupportedTxLinkSpeedMbps = try reader.readInt32()
            maxSupportedRxLinkSpeedMbps = try reader.readInt32()
            voipMode = try reader.readInt32()
            threadDeviceRole = try reader.readInt32()
            dataStallStatus = try reader.readInt32()
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(timestampMillis)
        parcel.append(rssi)
        parcel.append(linkSpeedMbps)
        parcel.append(txSuccess)
        parcel.append(txRetries)
        parcel.append(txBad)
        parcel.append(rxSuccess)
        parcel.append(radioOnMillis)
        parcel.append(radioTxMillis)
        parcel.append(radioRxMillis)
        parcel.append(scanMillis)
        parcel.append(nanScanMillis)
        parcel.append(backgroundScanMillis)
        parcel.append(roamScanMillis)
        parcel.append(pnoScanMillis)
        parcel.append(hotspot2ScanMillis)
        parcel.append(ccaBusyMillis)
        parcel.append(radioOnFrequencyMillis)
        parcel.append(beaconRx)
        parcel.append(probeStatus)
        parcel.append(probeElapsedMillis)
        parcel.append(probeMcsRate)
        parcel.append(rxLinkSpeedMbps)
        if release >= .android12 {
            parcel.append(timeSliceDutyCyclePercent)
            try parcel.appendTypedArray(contentionTimeStats)
            try parcel.appendTypedArray(rateStats)
            try parcel.appendTypedArray(radioStats)
            parcel.append(channelUtilizationRatio)
            parcel.append(isThroughputSufficient)
            parcel.append(isWifiScoringEnabled)
            parcel.append(isCellularDataAvailable)
        }
        parcel.append(cellularDataNetworkType)
        parcel.append(cellularSignalStrengthDbm)
        parcel.append(cellularSignalStrengthDb)
        parcel.append(isSameRegisteredCell)
        if release >= .android14 { try Self.write(linkStats, to: &parcel) }
        if release >= .android16 {
            parcel.append(linkCount)
            parcel.append(mloMode)
            parcel.append(txBytes)
            parcel.append(rxBytes)
            parcel.append(badLabelEventCount)
            parcel.append(frameworkState)
            parcel.append(isNetworkCapabilitiesDownstreamSufficient)
            parcel.append(isNetworkCapabilitiesUpstreamSufficient)
            parcel.append(isThroughputPredictorDownstreamSufficient)
            parcel.append(isThroughputPredictorUpstreamSufficient)
            parcel.append(isBluetoothConnected)
            parcel.append(uwbAdapterState)
            parcel.append(isLowLatencyActivated)
            parcel.append(maxSupportedTxLinkSpeedMbps)
            parcel.append(maxSupportedRxLinkSpeedMbps)
            parcel.append(voipMode)
            parcel.append(threadDeviceRole)
            parcel.append(dataStallStatus)
        }
    }

    /// `writeSparseArray`, which names the class of each.
    private static func write(_ stats: [Int32: LinkStats]?, to parcel: inout Parcel) throws {
        try parcel.appendSparseArray(stats?.mapValues { try Bundle.Value(parcelable: $0) })
    }

    private static func readLinkStats(from reader: inout Parcel.Reader) throws -> [Int32: LinkStats]? {
        try reader.readSparseArray()?.mapValues { value in
            guard let stats = try value.parcelable(as: LinkStats.self) else {
                throw ParcelableClassError(expected: LinkStats.javaClassName, actual: "\(value)")
            }
            return stats
        }
    }
}

extension WifiUsabilityStatsEntry {

    /// `WifiUsabilityStatsEntry.ContentionTimeStats`. How long it took to get to
    /// send.
    public struct ContentionTimeStats: BinderParcelable, Hashable, Sendable {

        public var minMicros: Int64 = 0
        public var maxMicros: Int64 = 0
        public var averageMicros: Int64 = 0
        public var sampleCount: Int64 = 0

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            minMicros = try reader.readInt64()
            maxMicros = try reader.readInt64()
            averageMicros = try reader.readInt64()
            sampleCount = try reader.readInt64()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(minMicros)
            parcel.append(maxMicros)
            parcel.append(averageMicros)
            parcel.append(sampleCount)
        }
    }

    /// `WifiUsabilityStatsEntry.RateStats`. What was sent and received at one
    /// rate.
    public struct RateStats: BinderParcelable, Hashable, Sendable {

        /// `WIFI_PREAMBLE_*`.
        public var preamble: Int32 = 0

        /// `WIFI_SPATIAL_STREAMS_*`.
        public var spatialStreams: Int32 = 0

        /// `WIFI_BANDWIDTH_*`.
        public var bandwidth: Int32 = 0

        public var mcsIndex: Int32 = 0
        public var bitRateKbps: Int32 = 0
        public var txMpdu: Int32 = 0
        public var rxMpdu: Int32 = 0
        public var lostMpdu: Int32 = 0
        public var retries: Int32 = 0

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            preamble = try reader.readInt32()
            spatialStreams = try reader.readInt32()
            bandwidth = try reader.readInt32()
            mcsIndex = try reader.readInt32()
            bitRateKbps = try reader.readInt32()
            txMpdu = try reader.readInt32()
            rxMpdu = try reader.readInt32()
            lostMpdu = try reader.readInt32()
            retries = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(preamble)
            parcel.append(spatialStreams)
            parcel.append(bandwidth)
            parcel.append(mcsIndex)
            parcel.append(bitRateKbps)
            parcel.append(txMpdu)
            parcel.append(rxMpdu)
            parcel.append(lostMpdu)
            parcel.append(retries)
        }
    }

    /// `WifiUsabilityStatsEntry.RadioStats`. The time that a radio was in use, in
    /// total.
    public struct RadioStats: BinderParcelable, Hashable, Sendable {

        public var radioId: Int32 = 0
        public var radioOnMillis: Int64 = 0
        public var radioTxMillis: Int64 = 0
        public var radioRxMillis: Int64 = 0
        public var scanMillis: Int64 = 0
        public var nanScanMillis: Int64 = 0
        public var backgroundScanMillis: Int64 = 0
        public var roamScanMillis: Int64 = 0
        public var pnoScanMillis: Int64 = 0
        public var hotspot2ScanMillis: Int64 = 0

        /// Android 16 and later.
        public var txMillisPerLevel: [Int32]?

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            radioId = try reader.readInt32()
            radioOnMillis = try reader.readInt64()
            radioTxMillis = try reader.readInt64()
            radioRxMillis = try reader.readInt64()
            scanMillis = try reader.readInt64()
            nanScanMillis = try reader.readInt64()
            backgroundScanMillis = try reader.readInt64()
            roamScanMillis = try reader.readInt64()
            pnoScanMillis = try reader.readInt64()
            hotspot2ScanMillis = try reader.readInt64()
            if release >= .android16 { txMillisPerLevel = try reader.readInt32Array() }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(radioId)
            parcel.append(radioOnMillis)
            parcel.append(radioTxMillis)
            parcel.append(radioRxMillis)
            parcel.append(scanMillis)
            parcel.append(nanScanMillis)
            parcel.append(backgroundScanMillis)
            parcel.append(roamScanMillis)
            parcel.append(pnoScanMillis)
            parcel.append(hotspot2ScanMillis)
            if release >= .android16 { parcel.appendInt32Array(txMillisPerLevel) }
        }
    }

    /// `WifiUsabilityStatsEntry.PacketStats`. Added in Android 16.
    public struct PacketStats: BinderParcelable, Hashable, Sendable {

        public var txSuccess: Int64 = 0
        public var txRetries: Int64 = 0
        public var txBad: Int64 = 0
        public var rxSuccess: Int64 = 0

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            txSuccess = try reader.readInt64()
            txRetries = try reader.readInt64()
            txBad = try reader.readInt64()
            rxSuccess = try reader.readInt64()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(txSuccess)
            parcel.append(txRetries)
            parcel.append(txBad)
            parcel.append(rxSuccess)
        }
    }

    /// `WifiUsabilityStatsEntry.PeerInfo`. Added in Android 16.
    public struct PeerInfo: BinderParcelable, Hashable, Sendable {

        public var stationCount: Int32 = 0
        public var channelUtilization: Int32 = 0
        public var rateStats: [RateStats]?

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            stationCount = try reader.readInt32()
            channelUtilization = try reader.readInt32()
            rateStats = try reader.readTypedArray(RateStats.self)
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(stationCount)
            parcel.append(channelUtilization)
            try parcel.appendTypedArray(rateStats)
        }
    }

    /// `WifiUsabilityStatsEntry.ScanResultWithSameFreq`. Added in Android 16.
    public struct ScanResultWithSameFrequency: BinderParcelable, Hashable, Sendable {

        public var timestampMicros: Int64 = 0
        public var rssi: Int32 = 0

        /// In MHz.
        public var frequency: Int32 = 0

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            timestampMicros = try reader.readInt64()
            rssi = try reader.readInt32()
            frequency = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(timestampMicros)
            parcel.append(rssi)
            parcel.append(frequency)
        }
    }

    /// `WifiUsabilityStatsEntry.LinkStats`. One link of a Wi-Fi 7 multi-link
    /// connection. Added in Android 14.
    public struct LinkStats: JavaParcelable, Hashable {

        public static var javaClassName: String { "android.net.wifi.WifiUsabilityStatsEntry$LinkStats" }

        public var linkId: Int32 = 0

        /// `LINK_STATE_*`.
        public var state: Int32 = 0

        public var radioId: Int32 = 0
        public var rssi: Int32 = 0

        /// In MHz. Android 16 and later.
        public var frequency: Int32 = 0

        /// Android 16 and later.
        public var managementRssi: Int32 = 0

        /// Android 16 and later.
        public var channelWidth: Int32 = 0

        /// Android 16 and later.
        public var centerFrequency0: Int32 = 0

        /// Android 16 and later.
        public var centerFrequency1: Int32 = 0

        public var txLinkSpeedMbps: Int32 = 0
        public var rxLinkSpeedMbps: Int32 = 0
        public var txSuccess: Int64 = 0
        public var txRetries: Int64 = 0
        public var txBad: Int64 = 0
        public var rxSuccess: Int64 = 0
        public var beaconRx: Int64 = 0
        public var timeSliceDutyCyclePercent: Int32 = 0
        public var ccaBusyMillis: Int64 = 0
        public var radioOnFrequencyMillis: Int64 = 0

        /// For each access category.
        public var contentionTimeStats: [ContentionTimeStats]?

        public var rateStats: [RateStats]?

        /// For each access category. Android 16 and later.
        public var packetStats: [PacketStats]?

        /// Android 16 and later.
        public var peerInfo: [PeerInfo]?

        /// Android 16 and later.
        public var scanResultsWithSameFrequency: [ScanResultWithSameFrequency]?

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            linkId = try reader.readInt32()
            state = try reader.readInt32()
            radioId = try reader.readInt32()
            rssi = try reader.readInt32()
            if release >= .android16 {
                frequency = try reader.readInt32()
                managementRssi = try reader.readInt32()
                channelWidth = try reader.readInt32()
                centerFrequency0 = try reader.readInt32()
                centerFrequency1 = try reader.readInt32()
            }
            txLinkSpeedMbps = try reader.readInt32()
            rxLinkSpeedMbps = try reader.readInt32()
            txSuccess = try reader.readInt64()
            txRetries = try reader.readInt64()
            txBad = try reader.readInt64()
            rxSuccess = try reader.readInt64()
            beaconRx = try reader.readInt64()
            timeSliceDutyCyclePercent = try reader.readInt32()
            ccaBusyMillis = try reader.readInt64()
            radioOnFrequencyMillis = try reader.readInt64()
            contentionTimeStats = try reader.readTypedArray(ContentionTimeStats.self)
            rateStats = try reader.readTypedArray(RateStats.self)
            if release >= .android16 {
                packetStats = try reader.readTypedArray(PacketStats.self)
                peerInfo = try reader.readTypedArray(PeerInfo.self)
                scanResultsWithSameFrequency = try reader.readTypedArray(ScanResultWithSameFrequency.self)
            }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(linkId)
            parcel.append(state)
            parcel.append(radioId)
            parcel.append(rssi)
            if release >= .android16 {
                parcel.append(frequency)
                parcel.append(managementRssi)
                parcel.append(channelWidth)
                parcel.append(centerFrequency0)
                parcel.append(centerFrequency1)
            }
            parcel.append(txLinkSpeedMbps)
            parcel.append(rxLinkSpeedMbps)
            parcel.append(txSuccess)
            parcel.append(txRetries)
            parcel.append(txBad)
            parcel.append(rxSuccess)
            parcel.append(beaconRx)
            parcel.append(timeSliceDutyCyclePercent)
            parcel.append(ccaBusyMillis)
            parcel.append(radioOnFrequencyMillis)
            try parcel.appendTypedArray(contentionTimeStats)
            try parcel.appendTypedArray(rateStats)
            if release >= .android16 {
                try parcel.appendTypedArray(packetStats)
                try parcel.appendTypedArray(peerInfo)
                try parcel.appendTypedArray(scanResultsWithSameFrequency)
            }
        }
    }
}
