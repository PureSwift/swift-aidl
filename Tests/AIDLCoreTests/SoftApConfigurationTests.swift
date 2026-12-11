@testable import AndroidFramework
import Binder
import Testing

/// `SoftApConfiguration` and `OuiKeyedData`, as their Java `writeToParcel`
/// writes them.
@Suite struct SoftApConfigurationTests {

    private static let bssid = MacAddress(rawValue: 0x0211_2233_4455)
    private static let blocked = MacAddress(rawValue: 0x0A0B_0C0D_0E0F)

    private static func configuration(_ release: AndroidRelease) -> SoftApConfiguration {
        var configuration = SoftApConfiguration(ssid: WifiSsid("Hotspot"), passphrase: "secret12", securityType: 1)
        configuration.bssid = bssid
        configuration.channels = release >= .android12 ? [2: 36, 1: 6] : [2: 36]
        configuration.maxNumberOfClients = 8
        configuration.shutdownTimeoutMillis = 600_000
        configuration.blockedClients = [blocked]
        if release >= .android12 {
            configuration.macRandomizationSetting = 2
            configuration.isUserConfiguration = false
        }
        if release >= .android13 {
            configuration.bridgedModeOpportunisticShutdownTimeoutMillis = 300_000
            configuration.vendorElements = [.init(id: 221, bytes: [0x00, 0x50, 0xF2])]
            configuration.allowedAcsChannels2g = [11, 1, 6]
            configuration.maxChannelBandwidth = 3
        }
        if release >= .android15 {
            configuration.vendorData = [OuiKeyedData(oui: 0x00_1A_11, data: PersistableBundle(["mode": .int(1)]))]
        }
        if release >= .android16 { configuration.isClientIsolationEnabled = true }
        return configuration
    }

    @Test(arguments: AndroidRelease.allCases)
    func matchesJava(release: AndroidRelease) throws {
        let configuration = Self.configuration(release)
        try AndroidRelease.$scoped.withValue(release) {
            var expected = Parcel()
            if release >= .android13 {
                expected.append("android.net.wifi.WifiSsid"); try WifiSsid("Hotspot").write(to: &expected)
            } else {
                expected.append("Hotspot")
            }
            expected.append("android.net.MacAddress"); expected.append(Int64(0x0211_2233_4455))
            expected.append("secret12")
            expected.append(false)  // hidden
            if release >= .android12 {
                expected.append(Int32(2))
                expected.append(Int32(1)); expected.append(Int32(6))  // sorted by band
                expected.append(Int32(2)); expected.append(Int32(36))
            } else {
                expected.append(Int32(2)); expected.append(Int32(36))
            }
            expected.append(Int32(1)); expected.append(Int32(8))  // security, clients
            expected.append(true); expected.append(Int64(600_000)); expected.append(false)
            expected.append(Int32(1)); expected.append(Int32(1)); expected.append(Int64(0x0A0B_0C0D_0E0F))  // blocked
            expected.append(Int32(0))  // allowed
            if release >= .android12 {
                expected.append(Int32(2)); expected.append(true); expected.append(true)
                if release >= .android13 { expected.append(true) }  // 802.11be
                expected.append(false)  // user configuration
            }
            if release >= .android13 {
                expected.append(Int64(300_000))
                expected.append(Int32(1)); expected.append(Int32(1))  // one vendor element, present
                expected.append(Int32(221)); expected.append(Int32(0)); expected.append(bytes: [0x00, 0x50, 0xF2])
                expected.appendNullString()  // no persistent randomized MAC
                expected.append(Int32(3)); for channel: Int32 in [1, 6, 11] { expected.append(channel) }
                expected.append(Int32(-1)); expected.append(Int32(-1))  // empty 5 and 6 GHz sets
                expected.append(Int32(3))
            }
            if release >= .android15 {
                expected.append(Int32(1))
                var value = Parcel()
                value.append("android.net.wifi.OuiKeyedData"); value.append(Int32(0x00_1A_11))
                try PersistableBundle(["mode": .int(1)]).write(to: &value)
                expected.append(Int32(4)); expected.append(Int32(value.bytes.count)); expected.appendRaw(value.bytes)
            }
            if release >= .android16 { expected.append(true) }

            var parcel = Parcel()
            try configuration.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
            var reader = parcel.reader()
            #expect(try SoftApConfiguration(from: &reader) == configuration)
            #expect(reader.isAtEnd)
        }
    }

    @Test func android11HasOneBand() throws {
        var configuration = SoftApConfiguration(ssid: WifiSsid("Hotspot"))
        configuration.channels = [1: 6, 2: 36]
        try AndroidRelease.$scoped.withValue(.android11) {
            var parcel = Parcel()
            #expect(throws: SoftApConfigurationError.multipleBands(2)) { try configuration.write(to: &parcel) }
        }
    }

    @Test func ouiKeyedDataMatchesJava() throws {
        let data = OuiKeyedData(oui: 0x00_50_F2, data: nil)
        var parcel = Parcel()
        try data.write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(0x00_50_F2)); expected.append(Int32(-1))
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try OuiKeyedData(from: &reader) == data)
    }
}
