import AIDLCore
import Binder
import Testing
@testable import AndroidFramework

/// Bluetooth and Wi-Fi parcelables that each blocked two client methods,
/// against their Java `writeToParcel` layouts.
@Suite struct BluetoothWifiBlockerTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on release: AndroidRelease = .android16, expected: (inout Parcel) throws -> Void
    ) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in
            var expectedParcel = Parcel()
            try expected(&expectedParcel)
            var parcel = Parcel()
            try value.write(to: &parcel)
            #expect(parcel.bytes == expectedParcel.bytes, "\(T.self) on \(release)")
            var reader = parcel.reader()
            #expect(try T(from: &reader) == value, "\(T.self) on \(release)")
            #expect(reader.isAtEnd)
        }
    }

    private static func ints(_ values: [Int32], to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    @Test func scanSettings() throws {
        try Self.check(BluetoothLeScanSettings(scanMode: 2, reportDelayMillis: 5_000, isLegacy: false, phy: 255)) {
            Self.ints([2, 1, 0], to: &$0); $0.append(Int64(5_000)); Self.ints([1, 3, 0, 255], to: &$0)
        }
    }

    @Test func advertisingSetParametersAcrossReleases() throws {
        let head: [Int32] = [1, 0, 1, 0, 1, 1, 3, 400, -15]
        var parameters = AdvertisingSetParameters(
            isConnectable: true, isLegacy: true, includeTxPower: true, secondaryPhy: 3, interval: 400,
            txPowerLevel: -15
        )
        try Self.check(parameters, on: .android12) { Self.ints(head, to: &$0) }
        parameters.ownAddressType = 1
        try Self.check(parameters, on: .android13) { Self.ints(head + [1], to: &$0) }
        parameters.isDiscoverable = false
        try Self.check(parameters, on: .android14) { Self.ints(head + [1, 0], to: &$0) }
        try Self.check(parameters, on: .android15) { Self.ints(head + [1, 0], to: &$0) }
        parameters.isDirected = true
        parameters.peerAddress = "00:11:22:AA:BB:CC"
        parameters.peerAddressType = 1
        try Self.check(parameters, on: .android16) {
            Self.ints(head + [1, 0, 1, 0], to: &$0); $0.append("00:11:22:AA:BB:CC"); $0.append(Int32(1))
        }
    }

    @Test func activityEnergyInfo() throws {
        let info = BluetoothActivityEnergyInfo(
            timestampMillis: 1, bluetoothStackState: 3, controllerTxTimeMillis: 2, controllerRxTimeMillis: 3,
            controllerIdleTimeMillis: 4, controllerEnergyUsed: 5,
            uidTraffic: [UidTraffic(appUid: 10_001, rxBytes: 6, txBytes: 7)]
        )
        try Self.check(info) {
            $0.append(Int64(1)); $0.append(Int32(3))
            for value: Int64 in [2, 3, 4, 5] { $0.append(value) }
            Self.ints([1, 1, 10_001], to: &$0); $0.append(Int64(6)); $0.append(Int64(7))
        }
    }

    @Test func avrcpPlayerSettings() throws {
        try Self.check(BluetoothAvrcpPlayerSettings(settings: 6, values: [4: 1, 2: 3])) {
            Self.ints([6, 2, 2, 3, 4, 1], to: &$0)
        }
    }

    @Test func leAudioCodecStatus() throws {
        let config = BluetoothLeAudioCodecConfig(
            codecType: 0, codecPriority: 1, sampleRate: 128, bitsPerSample: 2, channelCount: 3, frameDuration: 4,
            octetsPerFrame: 100, minOctetsPerFrame: 40, maxOctetsPerFrame: 120
        )
        let fields: [Int32] = [0, 1, 128, 2, 3, 4, 100, 40, 120]
        try Self.check(config) { Self.ints(fields, to: &$0) }
        let status = BluetoothLeAudioCodecStatus(
            outputCodecConfig: config, outputCodecsLocalCapabilities: [config], inputCodecsSelectableCapabilities: nil
        )
        try Self.check(status) {
            Self.ints([0, 1] + fields, to: &$0)
            Self.ints([0, 1, 1] + fields + [-1, 0], to: &$0)
        }
    }

    @Test func leBroadcastTypesAcrossReleases() throws {
        let metadata = BluetoothLeAudioContentMetadata(programInfo: "News", language: "eng")
        let settings = BluetoothLeBroadcastSettings(
            isPublicBroadcast: true, broadcastName: "Lobby", broadcastCode: [1, 2, 3, 4],
            subgroupSettings: [.init(preferredQuality: 1, contentMetadata: metadata)]
        )
        let device = BluetoothDevice(address: "00:11:22:AA:BB:CC")
        let state = BluetoothLeBroadcastReceiveState(
            sourceId: 1, sourceAddressType: 0, sourceDevice: device, sourceAdvertisingSid: 2, broadcastId: 3,
            paSyncState: 2, bigEncryptionState: 3, badCode: [1, 2, 3, 4], numberOfSubgroups: 1, bisSyncState: [5],
            subgroupMetadata: [metadata]
        )
        for release in [AndroidRelease.android15, .android16] {
            // The length comes twice before Android 16.
            func bytes(_ parcel: inout Parcel) {
                if release < .android16 { parcel.append(Int32(4)) }
                parcel.append(bytes: [1, 2, 3, 4])
            }
            try Self.check(settings, on: release) {
                $0.append(Int32(1)); $0.append("Lobby"); bytes(&$0)
                Self.ints([0, 1, 1, 1, 1], to: &$0); try metadata.write(to: &$0)
            }
            try Self.check(state, on: release) {
                Self.ints([1, 0, 1], to: &$0); try device.write(to: &$0)
                Self.ints([2, 3, 2, 3], to: &$0); bytes(&$0)
                Self.ints([1, 1, 6], to: &$0); $0.append(Int64(5))
                Self.ints([1, 1], to: &$0); try metadata.write(to: &$0)
            }
            var open = settings
            open.broadcastCode = nil
            open.subgroupSettings = []
            try Self.check(open, on: release) {
                $0.append(Int32(1)); $0.append("Lobby"); Self.ints([-1, 0, 0], to: &$0)
            }
        }
    }

    @Test func leCallWritesUuidInPlaceFromAndroid16() throws {
        let uuid = ParcelUuid(mostSignificantBits: 1, leastSignificantBits: 2)
        let call = BluetoothLeCall(uuid: uuid, uri: "tel:5551234", state: 3, callFlags: 1)
        for release in [AndroidRelease.android15, .android16] {
            try Self.check(call, on: release) {
                if release < .android16 { $0.append("android.os.ParcelUuid") }
                $0.append(Int64(1)); $0.append(Int64(2)); $0.append("tel:5551234"); $0.appendNullString()
                Self.ints([3, 1], to: &$0)
            }
        }
    }

    @Test func coexUnsafeChannel() throws {
        try Self.check(CoexUnsafeChannel(band: 1, channel: 6)) { Self.ints([1, 6, .max], to: &$0) }
    }

    @Test func wifiNetworkSelectionConfig() throws {
        let config = WifiNetworkSelectionConfig(
            isSufficiencyCheckEnabledWhenScreenOff: false, associatedNetworkSelectionOverride: 2,
            isLastSelectionWeightEnabled: false, rssi2Thresholds: [-90, -80, -70, -60],
            frequencyWeights: [5_180: 1, 2_412: 0]
        )
        try Self.check(config) {
            Self.ints([0, 1, 2, 1, 0], to: &$0)
            Self.ints([4, -90, -80, -70, -60, 4, 0, 0, 0, 0, 4, 0, 0, 0, 0], to: &$0)
            Self.ints([2, 2_412, 1, 0, 5_180, 1, 1], to: &$0)
        }
        var parcel = Parcel()
        Self.ints([0, 1, 2, 1, 0, 3, -90, -80, -70], to: &parcel)
        var reader = parcel.reader()
        #expect(throws: ParcelError.invalidLength(3)) { try WifiNetworkSelectionConfig(from: &reader) }
    }

    @Test func awareConfigsAcrossReleases() throws {
        var pairing = AwarePairingConfig(isPairingSetupEnabled: true, bootstrappingMethods: 3)
        try Self.check(pairing, on: .android15) { Self.ints([1, 0, 0, 3], to: &$0) }
        pairing.cipherSuites = 32
        try Self.check(pairing, on: .android16) { Self.ints([1, 0, 0, 3, 32], to: &$0) }
        pairing.cipherSuites = 16

        let security = WifiAwareDataPathSecurityConfig(passphrase: "secret12", cipherSuite: 1)
        try Self.check(security) {
            $0.append(Int32(-1)); $0.append("secret12"); Self.ints([-1, 1], to: &$0)
        }

        let vendorData = [OuiKeyedData(oui: 0x1234, data: nil)]
        var publish = PublishConfig(serviceName: [1, 2], matchFilter: [3], publishType: 1, isRangingEnabled: true)
        var subscribe = SubscribeConfig(
            serviceName: [1, 2], matchFilter: [3], subscribeType: 1, ttlSeconds: 9, maxDistanceMillimeters: 500
        )
        for release in [AndroidRelease.android12, .android13, .android14, .android15, .android16] {
            if release >= .android13 {
                publish.isInstantCommunicationModeEnabled = true
                publish.securityConfig = security
                subscribe.isInstantCommunicationModeEnabled = true
                subscribe.instantCommunicationBand = 2
            }
            if release >= .android14 {
                publish.pairingConfig = pairing
                subscribe.pairingConfig = pairing
                subscribe.isSuspendable = true
            }
            if release >= .android15 {
                publish.vendorData = vendorData
                subscribe.vendorData = vendorData
            }
            if release >= .android16 {
                publish.isPeriodicRangingResultsEnabled = true
                subscribe.isPeriodicRangingEnabled = true
                subscribe.channelWidth = 2
            }
            func head(_ parcel: inout Parcel) {
                parcel.append(bytes: [1, 2]); parcel.append(Int32(-1)); parcel.append(bytes: [3])
            }
            func pair(_ parcel: inout Parcel) throws {
                parcel.append("android.net.wifi.aware.AwarePairingConfig"); try pairing.write(to: &parcel)
            }
            try Self.check(publish, on: release) {
                head(&$0); Self.ints([1, 0, 1, 1], to: &$0)
                if release >= .android13 {
                    Self.ints([1, 1], to: &$0)
                    $0.append("android.net.wifi.aware.WifiAwareDataPathSecurityConfig"); try security.write(to: &$0)
                }
                if release >= .android14 { try pair(&$0); $0.append(Int32(0)) }
                if release >= .android15 { try $0.appendParcelableList(vendorData) }
                if release >= .android16 { $0.append(Int32(1)) }
            }
            try Self.check(subscribe, on: release) {
                head(&$0); Self.ints([1, 9, 1, 0, 0, 500, 1], to: &$0)
                if release >= .android13 { Self.ints([1, 2], to: &$0) }
                if release >= .android14 { try pair(&$0); $0.append(Int32(1)) }
                if release >= .android15 { try $0.appendParcelableList(vendorData) }
                if release >= .android16 { Self.ints([512, 1, 8, 2_437, 0, 0, 1, 2], to: &$0) }
            }
        }
    }

    @Test func scanSettingsAreNamedForTheirPackage() {
        #expect(AIDLFrameworkParcelables.swiftNames["android.bluetooth.le.ScanSettings"] == "BluetoothLeScanSettings")
    }
}
