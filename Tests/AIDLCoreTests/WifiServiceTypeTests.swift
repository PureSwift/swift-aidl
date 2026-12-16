@testable import AndroidFramework
import Binder
import Testing

/// The Wi-Fi Aware, Direct, ranging, discovery and Passpoint types, against field lists taken from each
/// release's Java `writeToParcel`.
@Suite struct WifiServiceTypeTests {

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

    private static let mac = MacAddress("02:00:00:00:00:01")!
    private static let vendor = OuiKeyedData(oui: 0x112233, data: PersistableBundle(["a": .int(1)]))

    // MARK: - Wi-Fi Aware

    @Test func aware() throws {
        var params = AwareParams()
        params.discoveryWindow24GHz = 1
        params.discoveryWindow5GHz = 2
        params.discoveryWindow6GHz = 3
        params.discoveryBeaconIntervalMillis = 4
        params.isDiscoveryWindowEarlyTerminationEnabled = true
        params.macRandomizationIntervalSeconds = 6
        try Self.check(params, from: .android13) { p, _ in Self.ints(1, 2, 3, 4, -1, 1, 6, to: &p) }

        let resources = AwareResources(
            availableDataPaths: 1, availablePublishSessions: 2, availableSubscribeSessions: 3
        )
        try Self.check(resources, from: .android12) { p, _ in Self.ints(1, 2, 3, to: &p) }

        let limits = Bundle(["key_max_service_name_length": .int(255)])
        try Self.check(WifiAwareCharacteristics(characteristics: limits), from: .android11) { p, _ in
            try limits.write(to: &p)
        }

        var request = WifiAwareConfigRequest()
        request.supports6GHzBand = true
        request.masterPreference = 7
        request.clusterLow = 8
        request.discoveryWindowInterval = [1, 2, 3]
        request.vendorData = [Self.vendor]
        try Self.check(request, from: .android11) { p, release in
            Self.ints(0, 1, 7, 8, 0xFFFF, 3, 1, 2, 3, to: &p)
            if release >= .android15 { try p.appendParcelableList([Self.vendor]) }
        }
    }

    // MARK: - Unsynchronized service discovery

    @Test func serviceDiscovery() throws {
        func shared(_ p: inout Parcel) {
            p.append(bytes: [1]); Self.ints(2, 3, to: &p); p.append(bytes: [4]); p.append(Int32(-1))
            p.append(bytes: [5, 6]); Self.ints(1, 2437, to: &p)
        }
        var publish = WifiUsdPublishConfig(serviceName: [1]), subscribe = WifiUsdSubscribeConfig(serviceName: [1])
        publish.ttlSeconds = 2
        publish.serviceProtocolType = 3
        publish.txMatchFilterTlv = [4]
        publish.serviceSpecificInfo = [5, 6]
        publish.operatingFrequencies = [2437]
        publish.solicitedTransmissionType = 7
        publish.announcementPeriodMillis = 8
        publish.areEventsEnabled = true
        try Self.check(publish, from: .android16) { p, _ in shared(&p); Self.ints(7, 8, 1, to: &p) }
        subscribe.ttlSeconds = 2
        subscribe.serviceProtocolType = 3
        subscribe.txMatchFilterTlv = [4]
        subscribe.serviceSpecificInfo = [5, 6]
        subscribe.operatingFrequencies = [2437]
        subscribe.subscribeType = 7
        subscribe.queryPeriodMillis = 8
        try Self.check(subscribe, from: .android16) { p, _ in shared(&p); Self.ints(7, 8, -1, to: &p) }
        try Self.check(WifiUsdCharacteristics(characteristics: nil), from: .android16) { p, _ in p.append(Int32(-1)) }
    }

    // MARK: - Wi-Fi Direct

    @Test func directLists() throws {
        let device = WifiP2pDevice(deviceName: "TV", deviceAddress: "02:00:00:00:00:01")
        try Self.check(WifiP2pDeviceList(devices: [device]), from: .android11) { p, _ in
            p.append(Int32(1))
            p.append("android.net.wifi.p2p.WifiP2pDevice")
            try device.write(to: &p)
        }
        let group = WifiP2pGroup(networkName: "DIRECT-x", owner: device)
        try Self.check(WifiP2pGroupList(groups: [group]), from: .android11) { p, _ in
            p.append(Int32(1))
            p.append("android.net.wifi.p2p.WifiP2pGroup")
            try group.write(to: &p)
        }
        try Self.check(WifiP2pGroupList(groups: []), from: .android11) { p, _ in p.append(Int32(0)) }
    }

    // MARK: - Ranging

    @Test func rangingRequest() throws {
        var pasn = PasnConfig(baseAkms: 2, ciphers: 8)
        pasn.password = "secret"
        pasn.ssid = WifiSsid("Home")
        pasn.comebackCookie = [9]
        var accessPoint = ResponderConfig(), peer = ResponderConfig()
        accessPoint.macAddress = Self.mac
        accessPoint.supports80211mc = true
        accessPoint.channelWidth = 2
        accessPoint.frequency = 5180
        accessPoint.centerFrequency0 = 5210
        accessPoint.centerFrequency1 = 3
        accessPoint.preamble = 4
        accessPoint.secureRangingConfig = SecureRangingConfig(pasnConfig: pasn)
        accessPoint.secureRangingConfig?.isRangingFrameProtectionEnabled = false
        peer.peerHandle = 12
        peer.responderType = 4
        peer.supports80211azNtb = true
        peer.ntbMinMeasurementMicros = 100
        var request = RangingRequest(peers: [accessPoint, peer])
        request.burstSize = 16
        request.securityMode = 2
        request.vendorData = [Self.vendor]

        func accessPointFields(_ p: inout Parcel, _ release: AndroidRelease) throws {
            p.append("android.net.wifi.rtt.ResponderConfig")
            p.append(Int32(1))
            try Self.mac.write(to: &p)
            Self.ints(0, 0, 1, to: &p)
            if release >= .android15 { p.append(Int32(0)) }
            Self.ints(2, 5180, 5210, 3, 4, to: &p)
            if release >= .android15 { Self.longs(250_000, 15_000_000, to: &p) }
            if release >= .android16 {
                p.append("android.net.wifi.rtt.SecureRangingConfig")
                Self.ints(1, 0, to: &p)
                p.append("android.net.wifi.rtt.PasnConfig")
                Self.ints(2, 8, to: &p)
                Self.strings("secret", "android.net.wifi.WifiSsid", to: &p)
                try WifiSsid("Home").write(to: &p)
                p.append(bytes: [9])
            }
        }
        func peerFields(_ p: inout Parcel, _ release: AndroidRelease) {
            p.append("android.net.wifi.rtt.ResponderConfig")
            Self.ints(0, 1, 12, 4, 0, to: &p)
            if release >= .android15 { p.append(Int32(1)) }
            Self.ints(0, 0, 0, 0, 0, to: &p)
            if release >= .android15 { Self.longs(100, 15_000_000, to: &p) }
            if release >= .android16 { Self.strings(nil, to: &p) }
        }
        func value(_ p: inout Parcel, _ release: AndroidRelease, _ write: (inout Parcel) throws -> Void) throws {
            var fields = Parcel()
            try write(&fields)
            p.append(Int32(4))
            if release >= .android13 { p.append(Int32(fields.count)) }
            try write(&p)
        }
        try Self.check(request, from: .android11) { p, release in
            p.append(Int32(2))
            try value(&p, release) { try accessPointFields(&$0, release) }
            try value(&p, release) { peerFields(&$0, release) }
            if release >= .android12 { p.append(Int32(16)) }
            if release >= .android16 { p.append(Int32(2)) }
            if release >= .android15 { try p.appendParcelableList([Self.vendor]) }
        }
    }

    // MARK: - Passpoint

    /// A `Bundle` with one map of strings, which `putSerializable` writes as
    /// `VAL_MAP`.
    private static func names(
        _ key: String, _ names: [(String, String)]?, to parcel: inout Parcel, _ release: AndroidRelease
    ) {
        func fields(_ p: inout Parcel) {
            p.append(Int32(1))
            p.append(key)
            guard let names else { p.append(Int32(-1)); return }
            var map = Parcel()
            map.append(Int32(names.count))
            for (language, name) in names {
                map.append(Int32(0)); map.append(language); map.append(Int32(0)); map.append(name)
            }
            p.append(Int32(2))
            if release >= .android13 { p.append(Int32(map.count)) }
            p.appendRaw(map.bytes)
        }
        var contents = Parcel()
        fields(&contents)
        parcel.append(Int32(contents.count))
        parcel.append(Int32(0x4C44_4E42))
        fields(&parcel)
    }

    @Test func osuProvider() throws {
        var provider = OsuProvider(ssid: WifiSsid("OSU"), friendlyNames: ["en": "One", "es": "Uno"])
        provider.serviceDescription = "description"
        provider.serverUri = "https://example.com"
        provider.networkAccessIdentifier = "nai"
        provider.methods = [1, 0]
        try Self.check(provider, from: .android11) { p, release in
            p.append("android.net.wifi.WifiSsid")
            try WifiSsid("OSU").write(to: &p)
            p.append("description")
            p.append("android.net.Uri$StringUri")
            try Uri("https://example.com").write(to: &p)
            p.append("nai")
            Self.ints(2, 1, 1, 1, 0, to: &p)
            Self.names("friendlyNameMap", [("en", "One"), ("es", "Uno")], to: &p, release)
        }
    }

    @Test func rejectsFriendlyNamesThatAreNotStrings() throws {
        var map = Parcel(), p = Parcel()
        try Map(["en": .int(1)]).write(to: &map)
        try Bundle(["friendlyNameMap": .lengthPrefixed(type: 2, bytes: map.bytes)]).write(to: &p)
        var reader = p.reader()
        #expect(throws: ParcelableClassError.self) { try reader.readNames(key: "friendlyNameMap") }
    }

    @Test func emptyPasspointConfiguration() throws {
        try Self.check(PasspointConfiguration(homeSp: nil, credential: nil), from: .android11) { p, release in
            Self.strings(nil, nil, nil, nil, to: &p)
            Self.ints(-1, .min, .min, to: &p)
            Self.longs(.min, .min, to: &p)
            Self.strings(nil, to: &p)
            Self.longs(.min, .min, .min, .min, to: &p)
            p.append(Int32(-1))
            Self.names("serviceFriendlyNames", nil, to: &p, release)
            Self.ints(-1, 1, 1, to: &p)
            if release >= .android12 { p.append(Int32(0)) }
            p.append(Int32(0))
            if release >= .android12 { Self.ints(-1, 0, 0, 0, to: &p); Self.strings(nil, to: &p) }
            if release >= .android13 { Self.strings(nil, to: &p) }
        }
    }

    private static var update: PasspointConfiguration.UpdateParameter {
        var update = PasspointConfiguration.UpdateParameter()
        update.updateIntervalMinutes = 60
        update.updateMethod = "SSP-ClientInitiated"
        update.restriction = "HomeSP"
        update.serverUri = "uri"
        update.username = "name"
        update.base64EncodedPassword = "cGFzcw=="
        update.trustRootCertUrl = "url"
        update.trustRootCertSha256Fingerprint = [1]
        update.caCertificate = [2, 3]
        return update
    }

    private static func update(to p: inout Parcel) {
        p.append("android.net.wifi.hotspot2.pps.UpdateParameter")
        p.append(Int64(60))
        strings("SSP-ClientInitiated", "HomeSP", "uri", "name", "cGFzcw==", "url", to: &p)
        p.append(bytes: [1])
        p.append(bytes: [2, 3])
    }

    @Test func passpointConfiguration() throws {
        typealias Configuration = PasspointConfiguration
        var home = Configuration.HomeSp()
        home.fqdn = "fqdn"
        home.friendlyName = "friendly"
        home.homeNetworkIds = ["b": -1, "a": 5]
        home.matchAllOis = [1]
        home.otherHomePartners = ["partner"]
        home.roamingConsortiumOis = [2, 3]

        var user = Configuration.Credential.UserCredential()
        user.username = "name"
        user.password = "cGFzcw=="
        user.isMachineManaged = true
        user.eapType = 21
        user.nonEapInnerMethod = "PAP"
        var certificate = Configuration.Credential.CertificateCredential()
        certificate.certificateType = "x509v3"
        certificate.certificateSha256Fingerprint = [8]
        var sim = Configuration.Credential.SimCredential()
        sim.imsi = "12345*"
        sim.eapType = 18
        var credential = Configuration.Credential()
        credential.creationTimeMillis = 1
        credential.expirationTimeMillis = 2
        credential.realm = "realm"
        credential.checksServerCertificateStatus = true
        credential.userCredential = user
        credential.certificateCredential = certificate
        credential.simCredential = sim
        credential.caCertificates = [[1], [2]]
        credential.clientCertificateChain = [[3]]
        credential.clientPrivateKey = .init(algorithm: "RSA", encoded: [4])
        credential.minimumTlsVersion = 3

        var partner = Configuration.Policy.RoamingPartner(), policy = Configuration.Policy()
        partner.fqdn = "other"
        partner.isFqdnExactMatch = true
        partner.priority = 4
        partner.countries = "US,JP"
        policy.minHomeDownlinkBandwidth = 1
        policy.minHomeUplinkBandwidth = 2
        policy.minRoamingDownlinkBandwidth = 3
        policy.minRoamingUplinkBandwidth = 4
        policy.excludedSsids = ["bad"]
        policy.requiredPorts = [17: "53", 6: "80,443"]
        policy.maximumBssLoad = 5
        policy.preferredRoamingPartners = [partner]
        policy.policyUpdate = Self.update

        var configuration = Configuration(homeSp: home, credential: credential)
        configuration.policy = policy
        configuration.subscriptionUpdate = Self.update
        configuration.trustRootCertificates = ["url": [7]]
        configuration.updateIdentifier = 1
        configuration.credentialPriority = 2
        configuration.subscriptionCreationTimeMillis = 3
        configuration.subscriptionExpirationTimeMillis = 4
        configuration.subscriptionType = "type"
        configuration.usageLimitPeriodMinutes = 5
        configuration.usageLimitStartTimeMillis = 6
        configuration.usageLimitDataMegabytes = 7
        configuration.usageLimitTimeMinutes = 8
        configuration.aaaServerTrustedNames = ["aaa"]
        configuration.serviceFriendlyNames = ["en": "One"]
        configuration.carrierId = 9
        configuration.isAutojoinEnabled = false
        configuration.isNonPersistentMacRandomizationEnabled = true
        configuration.meteredOverride = 1
        configuration.subscriptionId = 10
        configuration.isOemPaid = true
        configuration.decoratedIdentityPrefix = "prefix!"
        configuration.subscriptionGroup = ParcelUuid(mostSignificantBits: 1, leastSignificantBits: 2)

        try Self.check(configuration, from: .android11) { p, release in
            p.append("android.net.wifi.hotspot2.pps.HomeSp")
            Self.strings("fqdn", "friendly", nil, to: &p)
            p.append(Int32(2))
            p.append("a"); p.append(Int64(5)); p.append("b"); p.append(Int64(-1))
            p.append(Int32(1)); p.append(Int64(1)); p.append(Int32(-1))
            p.append(Int32(1)); p.append("partner")
            p.append(Int32(2)); Self.longs(2, 3, to: &p)

            p.append("android.net.wifi.hotspot2.pps.Credential")
            Self.longs(1, 2, to: &p)
            p.append("realm"); p.append(Int32(1))
            p.append("android.net.wifi.hotspot2.pps.Credential$UserCredential")
            Self.strings("name", "cGFzcw==", to: &p); p.append(Int32(1)); Self.strings(nil, to: &p)
            Self.ints(0, 21, to: &p); p.append("PAP")
            p.append("android.net.wifi.hotspot2.pps.Credential$CertificateCredential")
            p.append("x509v3"); p.append(bytes: [8])
            p.append("android.net.wifi.hotspot2.pps.Credential$SimCredential")
            p.append("12345*"); p.append(Int32(18))
            p.append(Int32(2)); p.append(bytes: [1]); p.append(bytes: [2])
            p.append(Int32(1)); p.append(bytes: [3])
            p.append("RSA"); p.append(bytes: [4])
            if release >= .android14 { p.append(Int32(3)) }

            p.append("android.net.wifi.hotspot2.pps.Policy")
            Self.longs(1, 2, 3, 4, to: &p)
            p.append(Int32(1)); p.append("bad")
            Self.ints(2, 6, to: &p); p.append("80,443"); p.append(Int32(17)); p.append("53")
            Self.ints(5, 1, to: &p)
            p.append("android.net.wifi.hotspot2.pps.Policy$RoamingPartner")
            p.append("other"); Self.ints(1, 4, to: &p); p.append("US,JP")
            Self.update(to: &p)

            Self.update(to: &p)
            p.append(Int32(1)); p.append("url"); p.append(bytes: [7])
            Self.ints(1, 2, to: &p)
            Self.longs(3, 4, to: &p)
            p.append("type")
            Self.longs(5, 6, 7, 8, to: &p)
            p.append(Int32(1)); p.append("aaa")
            Self.names("serviceFriendlyNames", [("en", "One")], to: &p, release)
            Self.ints(9, 0, 1, to: &p)
            if release >= .android12 { p.append(Int32(1)) }
            p.append(Int32(1))
            if release >= .android12 { Self.ints(10, 0, 1, 0, to: &p); p.append("prefix!") }
            if release >= .android13 { p.append("android.os.ParcelUuid"); Self.longs(1, 2, to: &p) }
        }
    }
}
