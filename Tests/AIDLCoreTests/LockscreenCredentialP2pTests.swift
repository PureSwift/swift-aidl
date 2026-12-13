import Binder
import Testing
@testable import AndroidFramework

/// `LockscreenCredential` and the Wi-Fi Direct group types against their
/// Java `writeToParcel` layouts.
@Suite struct LockscreenCredentialP2pTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on release: AndroidRelease, expected: (inout Parcel) throws -> Void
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

    // MARK: LockscreenCredential

    @Test func lockscreenCredentialAddsInvalidCharactersInAndroid15() throws {
        let pin = LockscreenCredential(type: .pin, credential: Array("1234".utf8))
        try Self.check(pin, on: .android14) {
            $0.append(Int32(3)); $0.append(bytes: Array("1234".utf8))
        }
        let password = LockscreenCredential(type: .password, credential: Array("pä".utf8), hasInvalidCharacters: true)
        try Self.check(password, on: .android15) {
            $0.append(Int32(4)); $0.append(bytes: Array("pä".utf8)); $0.append(true)
        }
        try Self.check(LockscreenCredential(type: .none, credential: nil), on: .android16) {
            $0.append(Int32(-1)); $0.appendNullBytes(); $0.append(false)
        }
    }

    // MARK: WifiP2pWfdInfo

    @Test func wfdInfoAddsR2InAndroid12() throws {
        let info = WifiP2pWfdInfo(isEnabled: true, deviceInfo: 0x11, controlPort: 7236, maxThroughput: 50, r2DeviceInfo: 2)
        try Self.check(WifiP2pWfdInfo(isEnabled: true, deviceInfo: 0x11, controlPort: 7236, maxThroughput: 50), on: .android11) {
            for value: Int32 in [1, 0x11, 7236, 50] { $0.append(value) }
        }
        try Self.check(info, on: .android12) {
            for value: Int32 in [1, 0x11, 7236, 50, 2] { $0.append(value) }
        }
    }

    // MARK: WifiP2pDevice

    private static let wfd = WifiP2pWfdInfo(isEnabled: true, deviceInfo: 1, controlPort: 2, maxThroughput: 3, r2DeviceInfo: 4)

    /// The fields every release writes after the addresses.
    private static func middle(_ parcel: inout Parcel) throws {
        parcel.append("10-0-1"); parcel.appendNullString()
        for value: Int32 in [0x188, 0x25, 0x2B, 3] { parcel.append(value) }
        parcel.append(Int32(1)); try wfd.write(to: &parcel)
    }

    @Test func wifiP2pDeviceOnAndroid11And13() throws {
        let device = WifiP2pDevice(
            deviceName: "Phone", deviceAddress: "02:00:00:00:00:01", primaryDeviceType: "10-0-1",
            wpsConfigMethodsSupported: 0x188, deviceCapability: 0x25, groupCapability: 0x2B, status: 3,
            wfdInfo: WifiP2pWfdInfo(isEnabled: true, deviceInfo: 1, controlPort: 2, maxThroughput: 3)
        )
        try Self.check(device, on: .android11) {
            $0.append("Phone"); $0.append("02:00:00:00:00:01")
            $0.append("10-0-1"); $0.appendNullString()
            for value: Int32 in [0x188, 0x25, 0x2B, 3, 1, 1, 1, 2, 3] { $0.append(value) }
        }
        var withElements = device
        withElements.wfdInfo = Self.wfd
        withElements.vendorElements = [WifiScanResult.InformationElement(id: 221, bytes: [0x50, 0x6F, 0x9A])]
        try Self.check(withElements, on: .android13) {
            $0.append("Phone"); $0.append("02:00:00:00:00:01")
            try Self.middle(&$0)
            $0.append(Int32(1)); $0.append(Int32(1)); $0.append(Int32(221)); $0.append(Int32(0)); $0.append(bytes: [0x50, 0x6F, 0x9A])
        }
    }

    @Test func wifiP2pDeviceOnAndroid15And16() throws {
        let mac = MacAddress(rawValue: 0x0200_0000_0002)
        var device = WifiP2pDevice(
            deviceName: "Phone", deviceAddress: "02:00:00:00:00:01", interfaceMacAddress: mac,
            ipAddress: [192, 168, 49, 2], primaryDeviceType: "10-0-1",
            wpsConfigMethodsSupported: 0x188, deviceCapability: 0x25, groupCapability: 0x2B, status: 3,
            wfdInfo: Self.wfd, vendorData: [OuiKeyedData(oui: 0x00_1A_11, data: PersistableBundle())]
        )
        func prefix(_ parcel: inout Parcel) throws {
            parcel.append("Phone"); parcel.append("02:00:00:00:00:01")
            try parcel.appendParcelable(mac)
            parcel.append(Int32(1)); parcel.append(bytes: [192, 168, 49, 2])
            try Self.middle(&parcel)
            parcel.append(Int32(0))  // no vendor elements
            try parcel.appendParcelableList(device.vendorData)
        }
        try Self.check(device, on: .android15) { try prefix(&$0) }
        device.pairingBootstrappingMethods = 0x3
        try Self.check(device, on: .android16) {
            try prefix(&$0)
            $0.append(Int32(0x3))
        }
    }

    @Test func wifiP2pDeviceRejectsAnInvalidIPAddress() throws {
        try AndroidRelease.$scoped.withValue(.android15) { () throws in
            var parcel = Parcel()
            #expect(throws: WifiP2pDeviceError.invalidIPAddressLength(3)) {
                try WifiP2pDevice(ipAddress: [1, 2, 3]).write(to: &parcel)
            }
            parcel = Parcel()
            parcel.append("a"); parcel.append("b"); parcel.appendNullString()
            parcel.append(Int32(1)); parcel.append(bytes: [1, 2, 3])
            var reader = parcel.reader()
            #expect(throws: WifiP2pDeviceError.invalidIPAddressLength(3)) { try WifiP2pDevice(from: &reader) }
        }
    }

    // MARK: WifiP2pGroup

    @Test func wifiP2pGroupAcrossReleases() throws {
        let owner = WifiP2pDevice(deviceName: "Owner", deviceAddress: "02:00:00:00:00:01", status: 0)
        let client = WifiP2pDevice(deviceName: "Client", deviceAddress: "02:00:00:00:00:02", status: 0)
        var group = WifiP2pGroup(
            networkName: "DIRECT-ab", owner: owner, isGroupOwner: true, clients: [client], passphrase: "secret12",
            interfaceName: "p2p-wlan0-0", networkId: WifiP2pGroup.persistentNetworkId, frequency: 2437
        )
        func head(_ parcel: inout Parcel) throws {
            parcel.append("DIRECT-ab")
            try parcel.appendParcelable(owner)
            parcel.append(Int32(1)); parcel.append(Int32(1))
            try parcel.appendParcelable(client)
            parcel.append("secret12"); parcel.append("p2p-wlan0-0"); parcel.append(Int32(-2))
        }
        for release in [AndroidRelease.android11, .android14] {
            try Self.check(group, on: release) { try head(&$0); $0.append(Int32(2437)) }
        }
        group.vendorData = [OuiKeyedData(oui: 1, data: nil)]
        try Self.check(group, on: .android15) {
            try head(&$0); $0.append(Int32(2437)); try $0.appendParcelableList(group.vendorData)
        }
        group.securityType = 2
        try Self.check(group, on: .android16) {
            try head(&$0); $0.append(Int32(2)); $0.append(Int32(2437)); try $0.appendParcelableList(group.vendorData)
        }
    }
}
