@testable import AndroidFramework
import Binder
import Testing

/// The `android.net.wifi` types of access points, scans and connections, against field lists taken from each
/// release's Java `writeToParcel`.
@Suite struct WifiTypeTests {

    /// Writes as `expected` on each release from the one that added the type,
    /// and reads back to what writes the same. On Android 16 it is equal too.
    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, from first: AndroidRelease, sourceLocation: SourceLocation = #_sourceLocation,
        expected: (inout Parcel, AndroidRelease) throws -> Void
    ) throws {
        for release in AndroidRelease.allCases where release >= first {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expectedParcel = Parcel(), parcel = Parcel(), again = Parcel()
                try expected(&expectedParcel, release)
                try value.write(to: &parcel)
                #expect(parcel == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                var reader = expectedParcel.reader()
                let read = try T(from: &reader)
                #expect(reader.isAtEnd, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                try read.write(to: &again)
                #expect(again == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                if release == .android16 { #expect(read == value, sourceLocation: sourceLocation) }
            }
        }
    }

    private static func ints(_ values: Int32..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func longs(_ values: Int64..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    /// Strings, or nulls.
    private static func strings(_ values: String?..., to parcel: inout Parcel) {
        for value in values { parcel.appendOptionalString(value) }
    }

    /// `writeParcelable`: the class name and the fields, or null.
    private static func object(_ value: (some JavaParcelable)?, to parcel: inout Parcel) throws {
        parcel.appendOptionalString(value.map { type(of: $0).javaClassName })
        try value?.write(to: &parcel)
    }

    private static let mac = MacAddress("02:00:00:00:00:01")!
    private static let mask = MacAddress("ff:ff:ff:00:00:00")!

    // MARK: - Small types

    @Test func smallTypes() throws {
        try Self.check(BlockingOption(disableTimeSeconds: 60, isBssidOnly: true), from: .android16) { p, _ in
            Self.ints(60, 1, to: &p)
        }
        try Self.check(MscsParams(frameClassifierFields: 0x3F, streamTimeoutMicros: 9), from: .android15) { p, _ in
            Self.ints(0x3F, 0xC0, 7, 9, to: &p)
        }
        let channel = WifiAvailableChannel(frequency: 5180, operatingModes: 3, channelWidth: 2)
        try Self.check(channel, from: .android12) { p, release in
            Self.ints(5180, 3, to: &p)
            if release >= .android15 { p.append(Int32(2)) }
        }
        try Self.check(WifiManager.AddNetworkResult(statusCode: 2, networkId: -1), from: .android12) { p, _ in
            Self.ints(2, -1, to: &p)
        }
        try Self.check(WifiConnectedSessionInfo(sessionId: 4, isUserSelected: true), from: .android12) { p, _ in
            Self.ints(4, 1, to: &p)
        }
    }

    /// A request from Java has the least interval twice.
    @Test func twtRequest() throws {
        let request = TwtRequest(
            minWakeDurationMicros: 1, maxWakeDurationMicros: 2, minWakeIntervalMicros: 3, maxWakeIntervalMicros: 4,
            linkId: 5
        )
        try Self.check(request, from: .android15) { p, _ in
            Self.ints(1, 2, to: &p); Self.longs(3, 4, to: &p); p.append(Int32(5))
        }
    }

    // MARK: - Hotspots

    @Test func softApCapability() throws {
        var capability = SoftApCapability(supportedFeatures: 1 << 40)
        capability.maximumSupportedClientNumber = 8
        capability.supportedChannels24GHz = [1, 6]
        capability.supportedChannels5GHz = [36]
        capability.supportedChannels60GHz = [2]
        capability.countryCode = "PE"
        try Self.check(capability, from: .android11) { p, release in
            p.append(Int64(1 << 40)); p.append(Int32(8))
            if release >= .android12 { Self.ints(2, 1, 6, 1, 36, 0, 1, 2, to: &p) }
            if release >= .android13 { p.append("PE") }
        }
    }

    private static let address = LinkAddress(address: [192, 168, 1, 1], prefixLength: 24)

    private static var tetheringRequest: TetheringRequest {
        var request = TetheringRequest(tetheringType: 3)
        request.localIPv4Address = address
        request.softApConfiguration = SoftApConfiguration(ssid: WifiSsid("Hotspot"))
        request.uid = 1000
        request.packageName = "android"
        request.interfaceName = "wlan1"
        return request
    }

    private static func tetheringFields(_ p: inout Parcel, _ release: AndroidRelease) throws {
        if release >= .android16 { p.append(Int32(0)) }
        ints(3, 1, to: &p)
        try address.write(to: &p)
        ints(0, 0, 1, 1, to: &p)
        if release >= .android16 {
            p.append(Int32(1))
            try SoftApConfiguration(ssid: WifiSsid("Hotspot")).write(to: &p)
            p.append(Int32(1000))
            strings("android", "wlan1", to: &p)
        }
    }

    @Test func softApState() throws {
        let state = SoftApState(state: 13, tetheringRequest: Self.tetheringRequest, interfaceName: "wlan1")
        try Self.check(state, from: .android15) { p, release in
            Self.ints(13, 0, to: &p)
            Self.strings(
                "android.net.TetheringManager$TetheringRequest", "android.net.TetheringRequestParcel", to: &p
            )
            var fields = Parcel()
            try Self.tetheringFields(&fields, release)
            p.append(Int32(fields.count + 4))
            try Self.tetheringFields(&p, release)
            p.append("wlan1")
        }
        try Self.check(SoftApState(state: 14, failureReason: 2), from: .android15) { p, _ in
            Self.ints(14, 2, to: &p); Self.strings(nil, nil, to: &p)
        }
    }

    /// The Connectivity module updates apart from the system, so its fields
    /// can be fewer or more than this knows.
    @Test func tetheringRequestOfAnotherVersion() throws {
        try AndroidRelease.$scoped.withValue(.android15) { () throws in
            var p = Parcel()
            p.append("android.net.TetheringRequestParcel")
            Self.ints(8, 3, 77, to: &p)
            var reader = p.reader()
            let short = try TetheringRequest(from: &reader)
            #expect(short.tetheringType == 3)
            #expect(short.connectivityScope == 0)
            #expect(try reader.readInt32() == 77)

            p = Parcel()
            p.append("android.net.TetheringRequestParcel")
            Self.ints(36, 3, 0, 0, 1, 0, 2, 55, 56, 77, to: &p)
            reader = p.reader()
            let long = try TetheringRequest(from: &reader)
            #expect(long.isExemptFromEntitlementCheck)
            #expect(long.connectivityScope == 2)
            #expect(try reader.readInt32() == 77)
        }
    }

    @Test func rejectsTetheringRequestsOfTheWrongSizeOrClass() throws {
        try AndroidRelease.$scoped.withValue(.android15) { () throws in
            for (name, size) in [
                ("android.net.TetheringRequestParcel", Int32(0)), ("android.net.TetheringRequestParcel", 400),
                ("android.net.TetheringRequestParcel", -4), ("java.lang.Object", 8),
            ] {
                var p = Parcel()
                p.append(name)
                Self.ints(size, 3, to: &p)
                var reader = p.reader()
                #expect(throws: (any Error).self) { try TetheringRequest(from: &reader) }
            }
        }
    }

    // MARK: - Connections

    @Test func wifiInfo() throws {
        let link = MloLink(band: 2, channel: 36, linkId: 1, state: 3)
        let element = WifiScanResult.InformationElement(id: 221, idExt: 0, bytes: [1, 2])
        let vendor = OuiKeyedData(oui: 0x112233, data: PersistableBundle(["a": .int(1)]))
        var info = WifiInfo()
        info.networkId = 1
        info.rssi = -50
        info.linkSpeed = 2
        info.txLinkSpeed = 3
        info.rxLinkSpeed = 4
        info.frequency = 5180
        info.ipAddress = [10, 0, 0, 2]
        info.ssid = WifiSsid("Home")
        info.bssid = "bssid"
        info.macAddress = "mac"
        info.isMetered = true
        info.isTrusted = true
        info.isOemPrivate = true
        info.score = 60
        info.txSuccess = 11
        info.txSuccessPerSecond = 1.5
        info.txRetries = 12
        info.txRetriesPerSecond = 2.5
        info.txBad = 13
        info.txBadPerSecond = 3.5
        info.rxSuccess = 14
        info.rxSuccessPerSecond = 4.5
        info.supplicantState = .completed
        info.requestingPackageName = "app"
        info.fqdn = "fqdn"
        info.providerFriendlyName = "provider"
        info.wifiStandard = 6
        info.maxSupportedTxLinkSpeed = 7
        info.maxSupportedRxLinkSpeed = 8
        info.passpointUniqueId = "passpoint"
        info.subscriptionId = 9
        info.informationElements = [element]
        info.isPrimary = 1
        info.securityType = 4
        info.isRestricted = true
        info.networkKey = "key"
        info.apMldMacAddress = Self.mac
        info.apMloLinkId = 10
        info.affiliatedMloLinks = [link]
        info.supportsTidToLinkMapping = true
        info.vendorData = [vendor]
        try Self.check(info, from: .android11) { p, release in
            Self.ints(1, -50, 2, 3, 4, 5180, 1, to: &p)
            p.append(bytes: [10, 0, 0, 2])
            p.append(Int32(1))
            try WifiSsid("Home").write(to: &p)
            Self.strings("bssid", "mac", to: &p)
            Self.ints(1, 0, 1, to: &p)
            if release >= .android12 { Self.ints(0, 1, 0, to: &p) }
            p.append(Int32(60))
            if release >= .android13 { p.append(Int32(1)) }
            p.append(Int64(11)); p.appendDouble(1.5); p.append(Int64(12)); p.appendDouble(2.5)
            p.append(Int64(13)); p.appendDouble(3.5); p.append(Int64(14)); p.appendDouble(4.5)
            p.append("COMPLETED")
            p.append(Int32(0))
            Self.strings("app", "fqdn", "provider", to: &p)
            Self.ints(6, 7, 8, to: &p)
            p.append("passpoint")
            if release >= .android12 {
                Self.ints(9, 1, 1, 221, 0, to: &p)
                p.append(bytes: [1, 2])
                Self.ints(1, 4, to: &p)
            }
            if release >= .android13 {
                p.append(Int32(1))
                p.append("key")
                try Self.object(Self.mac, to: &p)
                Self.ints(10, 1, 1, to: &p)
                try link.write(to: &p)
            }
            if release >= .android14 { p.append(Int32(1)) }
            if release >= .android15 { try p.appendParcelableList([vendor]) }
        }
    }

    /// As `new WifiInfo()`, but for the zero speeds that Java leaves there.
    @Test func emptyWifiInfo() throws {
        try Self.check(WifiInfo(), from: .android11) { p, release in
            Self.ints(-1, -127, -1, -1, -1, -1, 0, 0, to: &p)
            Self.strings(nil, "02:00:00:00:00:00", to: &p)
            Self.ints(0, 0, 0, to: &p)
            if release >= .android12 { Self.ints(0, 0, 0, to: &p) }
            p.append(Int32(0))
            if release >= .android13 { p.append(Int32(1)) }
            for _ in 0 ..< 4 { p.append(Int64(0)); p.appendDouble(0) }
            p.append("UNINITIALIZED")
            p.append(Int32(0))
            Self.strings(nil, nil, nil, to: &p)
            Self.ints(0, -1, -1, to: &p)
            Self.strings(nil, to: &p)
            if release >= .android12 { Self.ints(-1, -1, 0, -1, to: &p) }
            if release >= .android13 { p.append(Int32(0)); Self.strings(nil, nil, to: &p); Self.ints(-1, -1, to: &p) }
            if release >= .android14 { p.append(Int32(0)) }
            if release >= .android15 { p.append(Int32(0)) }
        }
    }

    @Test func rejectsUnknownSupplicantStates() throws {
        for name in ["CONNECTED", nil] {
            var p = Parcel()
            p.appendOptionalString(name)
            var reader = p.reader()
            #expect(throws: (any Error).self) { try SupplicantState(from: &reader) }
        }
    }

    // MARK: - Requests for networks

    @Test func networkSpecifier() throws {
        let pattern = PatternMatcher("Ho", type: .prefix), network = WifiConfiguration(ssid: "\"Home\"")
        var specifier = WifiNetworkSpecifier(
            ssidPattern: pattern, bssidPattern: Self.mac, bssidMask: Self.mask, wifiConfiguration: network
        )
        specifier.band = 2
        specifier.channelFrequencies = [5180]
        specifier.prefersSecondaryConnection = true
        try Self.check(specifier, from: .android11) { p, release in
            p.append("android.os.PatternMatcher")
            try pattern.write(to: &p)
            p.append("android.net.MacAddress")
            try Self.mac.write(to: &p)
            p.append("android.net.MacAddress")
            try Self.mask.write(to: &p)
            if release >= .android12 { p.append(Int32(2)) }
            p.append("android.net.wifi.WifiConfiguration")
            try network.write(to: &p)
            if release >= .android14 { Self.ints(1, 5180, to: &p) }
            if release >= .android16 { p.append(Int32(1)) }
        }
    }

    @Test func networkSuggestion() throws {
        let network = WifiConfiguration(ssid: "\"Home\"")
        let passpoint = PasspointConfiguration(homeSp: nil, credential: nil)
        var suggestion = WifiNetworkSuggestion(wifiConfiguration: network, passpointConfiguration: passpoint)
        suggestion.isUserInteractionRequired = true
        suggestion.isInitialAutoJoinEnabled = false
        suggestion.priorityGroup = 5
        try Self.check(suggestion, from: .android11) { p, release in
            p.append("android.net.wifi.WifiConfiguration")
            try network.write(to: &p)
            p.append("android.net.wifi.hotspot2.PasspointConfiguration")
            try passpoint.write(to: &p)
            Self.ints(0, 1, 1, 0, to: &p)
            if release >= .android12 { p.append(Int32(5)) }
        }
    }

    @Test func pnoSettings() throws {
        var settings = WifiScanner.PnoSettings(networks: [
            .init(ssid: "\"a\"", flags: 3, authentication: -1, frequencies: [2412]), .init(ssid: "\"b\""),
        ])
        settings.isConnected = true
        settings.min5GHzRssi = -80
        settings.min24GHzRssi = -81
        settings.min6GHzRssi = -82
        settings.scanIterations = 3
        settings.scanIntervalMultiplier = 4
        try Self.check(settings, from: .android11) { p, release in
            Self.ints(1, -80, -81, -82, to: &p)
            if release >= .android14 { Self.ints(3, 4, to: &p) }
            p.append(Int32(2))
            p.append("\"a\""); Self.ints(3, -1, 1, 2412, to: &p)
            p.append("\"b\""); Self.ints(0, 0, 0, to: &p)
        }
    }

    // MARK: - Usability

    /// Each field has a value of its own, so none can trade places.
    @Test func usabilityStats() throws {
        typealias Entry = WifiUsabilityStatsEntry
        var contention = Entry.ContentionTimeStats(), rate = Entry.RateStats(), radio = Entry.RadioStats()
        (contention.minMicros, contention.maxMicros) = (1, 2)
        (contention.averageMicros, contention.sampleCount) = (3, 4)
        (rate.preamble, rate.spatialStreams, rate.bandwidth, rate.mcsIndex, rate.bitRateKbps) = (1, 2, 3, 4, 5)
        (rate.txMpdu, rate.rxMpdu, rate.lostMpdu, rate.retries) = (6, 7, 8, 9)
        (radio.radioId, radio.radioOnMillis, radio.radioTxMillis, radio.radioRxMillis) = (1, 2, 3, 4)
        (radio.scanMillis, radio.nanScanMillis, radio.backgroundScanMillis) = (5, 6, 7)
        (radio.roamScanMillis, radio.pnoScanMillis, radio.hotspot2ScanMillis) = (8, 9, 10)
        radio.txMillisPerLevel = [11, 12]
        var packets = Entry.PacketStats(), peer = Entry.PeerInfo(), scan = Entry.ScanResultWithSameFrequency()
        (packets.txSuccess, packets.txRetries, packets.txBad, packets.rxSuccess) = (1, 2, 3, 4)
        (peer.stationCount, peer.channelUtilization, peer.rateStats) = (1, 2, [rate])
        (scan.timestampMicros, scan.rssi, scan.frequency) = (1, -2, 3)
        var link = Entry.LinkStats()
        (link.linkId, link.state, link.radioId, link.rssi) = (1, 2, 3, 4)
        (link.frequency, link.managementRssi, link.channelWidth) = (5, 6, 7)
        (link.centerFrequency0, link.centerFrequency1) = (8, 9)
        (link.txLinkSpeedMbps, link.rxLinkSpeedMbps) = (10, 11)
        (link.txSuccess, link.txRetries, link.txBad, link.rxSuccess, link.beaconRx) = (12, 13, 14, 15, 16)
        (link.timeSliceDutyCyclePercent, link.ccaBusyMillis, link.radioOnFrequencyMillis) = (17, 18, 19)
        link.contentionTimeStats = [contention]
        link.rateStats = [rate]
        link.packetStats = [packets]
        link.peerInfo = [peer]
        link.scanResultsWithSameFrequency = [scan]

        var entry = Entry()
        (entry.timestampMillis, entry.rssi, entry.linkSpeedMbps) = (1, -2, 3)
        (entry.txSuccess, entry.txRetries, entry.txBad, entry.rxSuccess) = (4, 5, 6, 7)
        (entry.radioOnMillis, entry.radioTxMillis, entry.radioRxMillis) = (8, 9, 10)
        (entry.scanMillis, entry.nanScanMillis, entry.backgroundScanMillis) = (11, 12, 13)
        (entry.roamScanMillis, entry.pnoScanMillis, entry.hotspot2ScanMillis) = (14, 15, 16)
        (entry.ccaBusyMillis, entry.radioOnFrequencyMillis, entry.beaconRx) = (17, 18, 19)
        (entry.probeStatus, entry.probeElapsedMillis, entry.probeMcsRate, entry.rxLinkSpeedMbps) = (20, 21, 22, 23)
        entry.timeSliceDutyCyclePercent = 24
        (entry.contentionTimeStats, entry.rateStats, entry.radioStats) = ([contention], [rate], [radio])
        entry.channelUtilizationRatio = 25
        entry.isWifiScoringEnabled = true
        (entry.cellularDataNetworkType, entry.cellularSignalStrengthDbm, entry.cellularSignalStrengthDb) = (26, 27, 28)
        entry.isSameRegisteredCell = true
        entry.linkStats = [1: link]
        (entry.linkCount, entry.mloMode, entry.txBytes, entry.rxBytes) = (29, 30, 31, 32)
        (entry.badLabelEventCount, entry.frameworkState) = (33, 34)
        entry.isNetworkCapabilitiesDownstreamSufficient = 35
        entry.isNetworkCapabilitiesUpstreamSufficient = 36
        entry.isThroughputPredictorDownstreamSufficient = 37
        entry.isThroughputPredictorUpstreamSufficient = 38
        (entry.isBluetoothConnected, entry.uwbAdapterState, entry.isLowLatencyActivated) = (true, 39, false)
        (entry.maxSupportedTxLinkSpeedMbps, entry.maxSupportedRxLinkSpeedMbps) = (40, 41)
        (entry.voipMode, entry.threadDeviceRole, entry.dataStallStatus) = (42, 43, 44)

        func contentions(_ p: inout Parcel) { Self.ints(1, 1, to: &p); Self.longs(1, 2, 3, 4, to: &p) }
        func rates(_ p: inout Parcel) { Self.ints(1, 1, 1, 2, 3, 4, 5, 6, 7, 8, 9, to: &p) }
        func linkFields(_ p: inout Parcel, _ release: AndroidRelease) {
            p.append("android.net.wifi.WifiUsabilityStatsEntry$LinkStats")
            Self.ints(1, 2, 3, 4, to: &p)
            if release >= .android16 { Self.ints(5, 6, 7, 8, 9, to: &p) }
            Self.ints(10, 11, to: &p)
            Self.longs(12, 13, 14, 15, 16, to: &p)
            p.append(Int32(17))
            Self.longs(18, 19, to: &p)
            contentions(&p)
            rates(&p)
            if release >= .android16 {
                Self.ints(1, 1, to: &p); Self.longs(1, 2, 3, 4, to: &p)
                Self.ints(1, 1, 1, 2, to: &p); rates(&p)
                Self.ints(1, 1, to: &p); p.append(Int64(1)); Self.ints(-2, 3, to: &p)
            }
        }
        try Self.check(entry, from: .android11) { p, release in
            p.append(Int64(1))
            Self.ints(-2, 3, to: &p)
            Self.longs(4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, to: &p)
            Self.ints(20, 21, 22, 23, to: &p)
            if release >= .android12 {
                p.append(Int32(24))
                contentions(&p)
                rates(&p)
                Self.ints(1, 1, 1, to: &p)
                Self.longs(2, 3, 4, 5, 6, 7, 8, 9, 10, to: &p)
                if release >= .android16 { Self.ints(2, 11, 12, to: &p) }
                Self.ints(25, 0, 1, 0, to: &p)
            }
            Self.ints(26, 27, 28, 1, to: &p)
            if release >= .android14 {
                var fields = Parcel()
                linkFields(&fields, release)
                Self.ints(1, 1, 4, Int32(fields.count), to: &p)
                linkFields(&p, release)
            }
            if release >= .android16 {
                Self.ints(29, 30, to: &p)
                Self.longs(31, 32, to: &p)
                Self.ints(33, 34, 35, 36, 37, 38, 1, 39, 0, 40, 41, 42, 43, 44, to: &p)
            }
        }
    }

    @Test func rejectsOtherObjectsAsLinkStats() throws {
        try AndroidRelease.$scoped.withValue(.android16) { () throws in
            var entry = WifiUsabilityStatsEntry(), p = Parcel()
            entry.linkStats = nil
            try entry.write(to: &p)
            let other = try Bundle.Value(parcelable: WifiSsid("x"))
            var values = Parcel()
            try values.appendSparseArray([1: other])
            var bytes = p.bytes
            // The null link stats come before sixteen ints and two longs.
            let offset = bytes.count - 4 * (2 + 14) - 16 - 4
            bytes.replaceSubrange(offset ..< offset + 4, with: values.bytes)
            var reader = Parcel(bytes: bytes).reader()
            #expect(throws: ParcelableClassError.self) { try WifiUsabilityStatsEntry(from: &reader) }
        }
    }
}
