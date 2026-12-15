@testable import AndroidFramework
import Binder
import Testing

/// `WifiConfiguration` and the types inside it, as their Java
/// `writeToParcel` writes them.
@Suite struct WifiConfigurationTests {

    private func roundTrip<Value: BinderParcelable & Equatable>(_ value: Value, _ expected: Parcel) throws {
        var parcel = Parcel()
        try value.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try Value(from: &reader) == value)
        #expect(reader.isAtEnd)
    }

    // MARK: - IP configuration

    @Test func linkAddressMatchesJava() throws {
        let address = LinkAddress(address: [192, 168, 1, 20], prefixLength: 24, flags: 0x80, deprecationTime: 5, expirationTime: 9)
        var expected = Parcel()
        expected.append(bytes: [192, 168, 1, 20])
        expected.append(Int32(24)); expected.append(Int32(0x80)); expected.append(Int32(0))
        expected.append(Int64(5)); expected.append(Int64(9))
        try roundTrip(address, expected)
    }

    @Test func proxyInfoMatchesJava() throws {
        let proxy = ProxyInfo(host: "proxy.example", port: 8080, exclusionList: "a,b", parsedExclusionList: ["a", "b"])
        var expected = Parcel()
        expected.append(Int32(0))  // no PAC
        expected.append(Int32(1)); expected.append("proxy.example"); expected.append(Int32(8080))
        expected.append("a,b")
        expected.append(Int32(2)); expected.append("a"); expected.append("b")
        try roundTrip(proxy, expected)

        let direct = ProxyInfo(host: nil, port: 0)
        expected = Parcel()
        expected.append(Int32(0)); expected.append(Int32(0)); expected.appendNullString(); expected.append(Int32(-1))
        try roundTrip(direct, expected)

        let pac = ProxyInfo(pacFileUrl: "http://example/proxy.pac", port: 3128)
        expected = Parcel()
        expected.append(Int32(1))
        expected.append(Int32(1)); expected.appendString8("http://example/proxy.pac")  // StringUri
        expected.append(Int32(3128))
        try roundTrip(pac, expected)
    }

    @Test(arguments: AndroidRelease.allCases)
    func staticIpConfigurationMatchesJava(release: AndroidRelease) throws {
        let ipv6: [UInt8] = [0xFE, 0x80] + Array(repeating: 0, count: 13) + [1]
        let configuration = StaticIpConfiguration(
            ipAddress: LinkAddress(address: [10, 0, 0, 2], prefixLength: 8),
            gateway: .init(bytes: [10, 0, 0, 1]),
            dnsServers: [.init(bytes: ipv6, scopeID: release >= .android12 ? 3 : 0), .init(bytes: ipv6)],
            domains: "example"
        )
        try AndroidRelease.$scoped.withValue(release) {
            var expected = Parcel()
            expected.append("android.net.LinkAddress")
            expected.append(bytes: [10, 0, 0, 2]); expected.append(Int32(8)); expected.append(Int32(0)); expected.append(Int32(0))
            expected.append(Int64(-1)); expected.append(Int64(-1))
            expected.append(bytes: [10, 0, 0, 1])  // IPv4: no scope
            expected.append(Int32(2))
            expected.append(bytes: ipv6)
            if release >= .android12 { expected.append(true); expected.append(Int32(3)) }
            expected.append(bytes: ipv6)
            if release >= .android12 { expected.append(false) }
            expected.append("example")
            try roundTrip(configuration, expected)
        }
    }

    @Test func ipConfigurationMatchesJava() throws {
        let configuration = IpConfiguration(ipAssignment: .dhcp, proxySettings: .static, httpProxy: ProxyInfo(host: "p", port: 1))
        var expected = Parcel()
        expected.append("DHCP"); expected.append("STATIC")
        expected.appendNullString()
        expected.append("android.net.ProxyInfo")
        expected.append(Int32(0)); expected.append(Int32(1)); expected.append("p"); expected.append(Int32(1))
        expected.appendNullString(); expected.append(Int32(-1))
        try roundTrip(configuration, expected)
    }

    @Test func ipConfigurationRejectsUnknownNames() throws {
        var parcel = Parcel()
        parcel.append("BOOTP"); parcel.append("NONE"); parcel.appendNullString(); parcel.appendNullString()
        var reader = parcel.reader()
        #expect(throws: IpConfigurationError.unknownIpAssignment("BOOTP")) { try IpConfiguration(from: &reader) }
    }

    // MARK: - Security

    private static var securityParams: SecurityParams {
        var params = SecurityParams(securityType: 4)
        params.allowedKeyManagement = [8]
        params.allowedProtocols = [1]
        params.allowedPairwiseCiphers = [2, 3]
        params.requiresPmf = true
        return params
    }

    /// `SecurityParams` as Java writes it, built field by field.
    private static func appendSecurityParams(to parcel: inout Parcel) {
        parcel.append(Int32(4)); parcel.append(true)
        parcel.append(Int32(1)); parcel.append(Int32(8))  // key management
        parcel.append(Int32(1)); parcel.append(Int32(1))  // protocols
        parcel.append(Int32(0))  // auth algorithms
        parcel.append(Int32(2)); parcel.append(Int32(2)); parcel.append(Int32(3))  // pairwise
        for _ in 0 ..< 3 { parcel.append(Int32(0)) }  // group, management, suite B
        parcel.append(true); parcel.append(false); parcel.append(false); parcel.append(false)
    }

    @Test func securityParamsMatchJava() throws {
        var expected = Parcel()
        Self.appendSecurityParams(to: &expected)
        try roundTrip(Self.securityParams, expected)
    }

    private static func enterpriseConfig(_ release: AndroidRelease) -> WifiEnterpriseConfig {
        var config = WifiEnterpriseConfig(eapMethod: 0, phase2Method: 4, fields: ["password": "pw", "identity": "me"])
        config.caCertificates = [[0x30, 0x82], [0x30, 0x81, 0x01]]
        config.clientPrivateKey = .init(algorithm: "RSA", encoded: [0x30, 0x00])
        config.ocsp = 1
        if release >= .android12 { config.keyChainAlias = "alias" }
        if release >= .android13 { config.isTrustOnFirstUseEnabled = true }
        if release >= .android14 { config.minimumTlsVersion = 2 }
        if release >= .android15 { config.tofuDialogState = 1; config.tofuConnectionState = 2 }
        return config
    }

    private static func appendEnterpriseConfig(_ release: AndroidRelease, to parcel: inout Parcel) throws {
        if release >= .android14 {
            try Bundle(["identity": .string("me"), "password": .string("pw")]).write(to: &parcel)
        } else {
            parcel.append(Int32(2))
            parcel.append("identity"); parcel.append("me")
            parcel.append("password"); parcel.append("pw")
        }
        parcel.append(Int32(0)); parcel.append(Int32(4))
        parcel.append(Int32(2)); parcel.append(bytes: [0x30, 0x82]); parcel.append(bytes: [0x30, 0x81, 0x01])
        parcel.append("RSA"); parcel.append(bytes: [0x30, 0x00])
        parcel.append(Int32(0))  // no client chain
        if release >= .android12 { parcel.append("alias") }
        parcel.append(false); parcel.append(false); parcel.append(Int32(1))
        if release >= .android13 { parcel.append(true); parcel.append(false) }
        if release >= .android14 { parcel.append(Int32(2)) }
        if release >= .android15 { parcel.append(Int32(1)); parcel.append(Int32(2)) }
    }

    @Test(arguments: AndroidRelease.allCases)
    func enterpriseConfigMatchesJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var expected = Parcel()
            try Self.appendEnterpriseConfig(release, to: &expected)
            try roundTrip(Self.enterpriseConfig(release), expected)
        }
    }

    // MARK: - WifiConfiguration

    private static let mac = MacAddress(rawValue: 0x0211_2233_4455)
    private static let uuid = ParcelUuid(mostSignificantBits: 1, leastSignificantBits: 2)

    private static func configuration(_ release: AndroidRelease) -> WifiConfiguration {
        var config = WifiConfiguration(ssid: "\"Home\"", preSharedKey: "\"password\"")
        config.networkId = 7
        config.status = 2
        config.networkSelectionStatus.disableReason = 2
        config.networkSelectionStatus.disableReasonCounters = [0, 1, 3]
        config.networkSelectionStatus.disableTime = 1000
        config.networkSelectionStatus.connectChoice = "\"Other\"WPA_PSK"
        config.networkSelectionStatus.hasEverConnected = true
        if release >= .android12 { config.networkSelectionStatus.connectChoiceRssi = -60 }
        if release >= .android13 { config.networkSelectionStatus.candidateSecurityParams = securityParams }
        if release >= .android14 { config.networkSelectionStatus.disableEndTime = 2000 }
        if release >= .android15 { config.networkSelectionStatus.hasEverValidatedInternetAccess = true }
        config.roamingConsortiumIds = [0x5A03BA]
        config.allowedKeyManagement = [1]
        config.allowedProtocols = [1, 0]
        config.enterpriseConfig = nil
        config.ipConfiguration = IpConfiguration(ipAssignment: .dhcp, proxySettings: .none)
        config.creatorName = "com.example"
        config.randomizedMacAddress = mac
        if release >= .android12 {
            config.securityParams = [securityParams]
            config.isOemPaid = true
            config.recentFailureLastUpdateTimeSinceBootMillis = 42
            config.subscriptionId = 3
        }
        if release == .android13 { config.isDbsSecondaryInternet = true }
        if release >= .android13 {
            config.isRepeaterEnabled = true
            config.subscriptionGroup = uuid
            config.bssidAllowlist = [mac]
            config.dppConnector = [1, 2, 3]
        }
        if release >= .android14 {
            config.isUserSelected = true
            config.encryptedPreSharedKey = [9, 9]
        }
        if release >= .android15 {
            config.isSendDhcpHostnameEnabled = false
            config.vendorData = [OuiKeyedData(oui: 0x00_1A_11, data: nil)]
        }
        return config
    }

    /// A length-prefixed `VAL_PARCELABLE`, as `writeValue` writes one.
    private static func appendValue(_ className: String, to parcel: inout Parcel, body: (inout Parcel) -> Void) {
        var value = Parcel()
        value.append(className)
        body(&value)
        parcel.append(Int32(4)); parcel.append(Int32(value.bytes.count)); parcel.appendRaw(value.bytes)
    }

    @Test(arguments: AndroidRelease.allCases)
    func matchesJava(release: AndroidRelease) throws {
        let reasons = [AndroidRelease.android11: 10, .android12: 13, .android12L: 13, .android13: 13, .android14: 15][release] ?? 16
        try AndroidRelease.$scoped.withValue(release) {
            var e = Parcel()
            e.append(Int32(7)); e.append(Int32(2))
            // NetworkSelectionStatus
            e.append(Int32(0)); e.append(Int32(2))
            for index in 0 ..< reasons { e.append(Int32([0, 1, 3].indices.contains(index) ? [0, 1, 3][index] : 0)) }
            e.append(Int64(1000))
            if release >= .android14 { e.append(Int64(2000)) }
            e.appendNullString()  // BSSID
            e.append(Int32(1)); e.append("\"Other\"WPA_PSK")
            if release >= .android12 { e.append(Int32(-60)) }
            e.append(Int32(1))  // ever connected
            if release >= .android12 { e.append(Int32(1)) }  // never detected a captive portal
            if release >= .android15 { e.append(true) }
            if release >= .android13 {
                e.append("android.net.wifi.SecurityParams"); Self.appendSecurityParams(to: &e)
                e.appendNullString()
            }
            // WifiConfiguration
            e.append("\"Home\""); e.appendNullString()
            e.append(Int32(0)); e.append(Int32(0))  // AP band, channel
            e.appendNullString(); e.appendNullString(); e.append(Int32(0))
            e.append(Int32(1)); e.append(Int64(0x5A03BA))
            e.append("\"password\"")
            for _ in 0 ..< 4 { e.appendNullString() }
            e.append(Int32(0)); e.append(Int32(0))  // WEP index, priority
            if release >= .android12 { e.append(Int32(0)) }  // deletion priority
            e.append(Int32(0)); e.append(Int32(0)); e.appendNullString()  // hidden, PMF, update ID
            e.append(Int32(1)); e.append(Int32(1))  // key management
            e.append(Int32(2)); e.append(Int32(0)); e.append(Int32(1))  // protocols, ascending
            for _ in 0 ..< 5 { e.append(Int32(0)) }
            if release >= .android12 {
                e.append(Int32(1))
                if release >= .android13 { e.append("android.net.wifi.SecurityParams") }
                Self.appendSecurityParams(to: &e)
            }
            e.appendNullString()  // no enterprise config
            e.append("android.net.IpConfiguration"); e.append("DHCP"); e.append("NONE"); e.appendNullString(); e.appendNullString()
            e.appendNullString(); e.appendNullString()  // DHCP server, gateway MAC
            e.append(Int32(0)); e.append(Int32(0)); e.append(Int32(0)); e.append(Int32(1))  // validated, legacy, ephemeral, trusted
            if release >= .android12 { e.append(Int32(1)); e.append(Int32(0)); e.append(Int32(0)) }
            e.append(Int32(0)); e.append(Int32(0))  // suggestion, specifier
            if release == .android13 { e.append(Int32(1)) }
            e.append(Int32(0))  // metered hint
            if release >= .android13 { e.append(true) }
            e.append(Int32(0)); e.append(Int32(0))  // metered override, external scores
            e.append(Int32(-1)); e.append(Int32(0)); e.append(Int32(-1))  // UIDs
            e.append("com.example"); e.appendNullString()
            for _ in 0 ..< 3 { e.append(Int32(0)) }
            e.append(true)  // autojoin
            e.append(Int32(0)); e.append(Int32(0)); e.append(Int32(1))  // reports, expected, shared
            e.appendNullString()  // Passpoint tree
            e.append(Int32(0))
            if release >= .android12 { e.append(Int64(42)) }
            e.append("android.net.MacAddress"); e.append(Int64(0x0211_2233_4455))
            e.append(Int32(1))  // MAC randomization
            if release >= .android15 { e.append(false) }
            e.append(Int32(0)); e.append(Int64(0))  // OSU, expiration
            if release >= .android12 { e.append(Int64(0)) }
            e.append(Int32(-1)); e.appendNullString()  // carrier, Passpoint ID
            if release >= .android12 { e.append(Int32(3)) }
            if release >= .android13 {
                e.append(false)
                e.append("android.os.ParcelUuid"); e.append(Int64(1)); e.append(Int64(2))
                e.append(Int32(1))
                Self.appendValue("android.net.MacAddress", to: &e) { $0.append(Int64(0x0211_2233_4455)) }
                e.append(false)
                e.append(bytes: []); e.append(bytes: [1, 2, 3]); e.append(bytes: []); e.append(bytes: [])
            }
            if release >= .android14 {
                e.append(false); e.append(true); e.append(false)
                e.append(bytes: [9, 9]); e.append(bytes: [])
            }
            if release >= .android15 {
                e.append(false)
                e.append(Int32(1))
                Self.appendValue("android.net.wifi.OuiKeyedData", to: &e) { $0.append(Int32(0x00_1A_11)); $0.append(Int32(-1)) }
                e.append(true)  // Wi-Fi 7
            }

            let config = Self.configuration(release)
            var parcel = Parcel()
            try config.write(to: &parcel)
            #expect(parcel.bytes == e.bytes)
            var reader = parcel.reader()
            #expect(try WifiConfiguration(from: &reader) == config)
            #expect(reader.isAtEnd)
        }
    }

    @Test func carriesAnEnterpriseConfig() throws {
        var config = WifiConfiguration(ssid: "\"Corp\"")
        config.enterpriseConfig = Self.enterpriseConfig(.android16)
        var parcel = Parcel()
        try config.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try WifiConfiguration(from: &reader) == config)
    }
}
