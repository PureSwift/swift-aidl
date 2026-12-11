import AIDLCore
@testable import AndroidFramework
import Binder
import Foundation
import Testing

/// The Bluetooth LE and Wi-Fi `ScanResult`s, `MloLink` and `MacAddress`, as
/// their Java `writeToParcel` writes them.
@Suite struct ScanResultTests {

    /// Writes `value`, checks the bytes, and reads it back to the end.
    private func roundTrip<T: BinderParcelable & Equatable>(_ value: T, _ expected: Parcel) throws {
        var parcel = Parcel()
        try value.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try T(from: &reader) == value)
        #expect(reader.isAtEnd)
    }

    @Test func macAddressMatchesJava() throws {
        let address = try #require(MacAddress("00:11:22:aa:bb:cc"))
        #expect(address.rawValue == 0x0011_22AA_BBCC)
        #expect(address.description == "00:11:22:aa:bb:cc")
        #expect(MacAddress("00:11:22:aa:bb") == nil && MacAddress(bytes: [1, 2]) == nil)
        var expected = Parcel()
        expected.append(Int64(0x0011_22AA_BBCC))
        try roundTrip(address, expected)
    }

    @Test func bluetoothLeScanResultMatchesJava() throws {
        let device = BluetoothDevice(address: "00:11:22:AA:BB:CC")
        let result = BluetoothLeScanResult(
            device: device, scanRecord: [0x02, 0x01, 0x06], rssi: -60, timestampNanos: 1_000_000,
            eventType: 0x1B, primaryPhy: 1, secondaryPhy: 2, advertisingSid: 3, txPower: -4,
            periodicAdvertisingInterval: 5
        )
        var expected = Parcel()
        expected.append(Int32(1)); try device.write(to: &expected)
        expected.append(Int32(1)); expected.append(bytes: [0x02, 0x01, 0x06])
        expected.append(Int32(-60)); expected.append(Int64(1_000_000))
        for value: Int32 in [0x1B, 1, 2, 3, -4, 5] { expected.append(value) }
        try roundTrip(result, expected)

        var empty = Parcel()
        empty.append(Int32(0)); empty.append(Int32(0))
        empty.append(Int32(-90)); empty.append(Int64(7))
        for value: Int32 in [0x11, 1, 0, 255, 127, 0] { empty.append(value) }
        try roundTrip(BluetoothLeScanResult(device: nil, scanRecord: nil, rssi: -90, timestampNanos: 7), empty)
    }

    private static let apAddress = MacAddress(rawValue: 0x0211_2233_4455)

    private static func link(_ release: AndroidRelease) -> MloLink {
        var link = MloLink(band: 2, channel: 36, linkId: 1, state: 3)
        link.apMacAddress = apAddress
        if release >= .android14 { link.rssi = -55; link.rxLinkSpeed = 1200; link.txLinkSpeed = 960 }
        if release >= .android15 {
            link.lostTxPacketsPerSecond = 0.5; link.successfulTxPacketsPerSecond = 100
            link.successfulRxPacketsPerSecond = 200; link.retriedTxPacketsPerSecond = 1.25
            link.txBad = 1; link.txRetries = 2; link.txSuccess = 3; link.rxSuccess = 4
        }
        return link
    }

    private static func appendLink(_ release: AndroidRelease, to expected: inout Parcel) {
        for value: Int32 in [2, 36, 1, 3] { expected.append(value) }
        if release >= .android14 { for value: Int32 in [-55, 1200, 960] { expected.append(value) } }
        expected.append("android.net.MacAddress"); expected.append(Int64(0x0211_2233_4455))
        expected.appendNullString()  // no station address
        if release >= .android15 {
            for value: Double in [0.5, 100, 200, 1.25] { expected.append(bitPattern: value.bitPattern) }
            for value: Int64 in [1, 2, 3, 4] { expected.append(value) }
        }
    }

    @Test(arguments: [AndroidRelease.android13, .android14, .android15, .android16])
    func mloLinkMatchesJava(release: AndroidRelease) throws {
        var expected = Parcel()
        Self.appendLink(release, to: &expected)
        try AndroidRelease.$scoped.withValue(release) { try roundTrip(Self.link(release), expected) }
    }

    @Test(arguments: AndroidRelease.allCases)
    func wifiScanResultMatchesJava(release: AndroidRelease) throws {
        var result = WifiScanResult(wifiSsid: WifiSsid("Home"), ssid: "\"Home\"", bssid: "02:11:22:33:44:55")
        result.capabilities = "[WPA2-PSK-CCMP][ESS]"
        result.level = -50; result.frequency = 5180; result.timestamp = 123_456
        result.channelWidth = 2; result.centerFreq0 = 5190; result.wifiStandard = 5; result.seen = 999
        result.flags = 1
        result.informationElements = [.init(id: 0, bytes: Array("Home".utf8)), .init(id: 255, idExt: 35, bytes: [1, 2, 3])]
        result.anqpLines = ["line", nil]
        result.anqpElements = [.init(vendorId: 0x506F9A, elementId: 1, payload: [9, 8])]
        result.radioChainInfos = [.init(id: 0, level: -52), .init(id: 1, level: -54)]
        if release >= .android12 { result.ifaceName = "wlan0" }
        if release >= .android13 {
            result.apMldMacAddress = Self.apAddress
            result.apMloLinkId = 1
            result.affiliatedMloLinks = [Self.link(release)]
        }

        try AndroidRelease.$scoped.withValue(release) {
            var expected = Parcel()
            expected.append(Int32(1)); try WifiSsid("Home").write(to: &expected)
            expected.append("\"Home\""); expected.append("02:11:22:33:44:55")
            expected.append(Int64(0)); expected.append(Int32(0))  // HESSID, ANQP domain
            expected.append("[WPA2-PSK-CCMP][ESS]")
            expected.append(Int32(-50)); expected.append(Int32(5180)); expected.append(Int64(123_456))
            for value: Int32 in [0, 0, 2, 5190, 0, 5] { expected.append(value) }  // distances, width, centers, standard
            expected.append(Int64(999))
            expected.append(Int32(0)); expected.append(Int32(0))  // untrusted, usage
            expected.append(""); expected.append("")  // venue, operator
            expected.append(Int64(1))
            expected.append(Int32(2))
            for (id, idExt, bytes) in [(Int32(0), Int32(0), Array("Home".utf8)), (255, 35, [1, 2, 3])] {
                if release >= .android12 { expected.append(Int32(1)) }
                expected.append(id); expected.append(idExt)
                if release < .android12 { expected.append(Int32(bytes.count)) }
                expected.append(bytes: bytes)
            }
            expected.append(Int32(2)); expected.append("line"); expected.appendNullString()
            expected.append(Int32(1)); expected.append(Int32(0x506F9A)); expected.append(Int32(1))
            expected.append(Int32(2)); expected.append(bytes: [9, 8])
            expected.append(Int32(2))
            for (id, level): (Int32, Int32) in [(0, -52), (1, -54)] { expected.append(id); expected.append(level) }
            if release >= .android12 { expected.append("wlan0") }
            if release >= .android13 {
                expected.append("android.net.MacAddress"); expected.append(Int64(0x0211_2233_4455))
                expected.append(Int32(1))
                expected.append(Int32(1)); expected.append(Int32(1))  // one link, present
                Self.appendLink(release, to: &expected)
            }
            try roundTrip(result, expected)
        }
    }

    @Test func android11RejectsMismatchedElementLength() throws {
        var parcel = Parcel()
        try AndroidRelease.$scoped.withValue(.android11) {
            var result = WifiScanResult()
            result.informationElements = [.init(id: 0, bytes: [1, 2])]
            try result.write(to: &parcel)
        }
        // The information element's length is right after the flags; make it 3.
        var bytes = parcel.bytes
        let elementLength = bytes.indices.dropLast(3).first { index in
            bytes[index ..< index + 12] == [2, 0, 0, 0, 2, 0, 0, 0, 1, 2, 0, 0][...]
        }
        let index = try #require(elementLength)
        bytes[index] = 3
        var reader = Parcel(bytes: bytes).reader()
        try AndroidRelease.$scoped.withValue(.android11) {
            #expect(throws: ParcelError.self) { try WifiScanResult(from: &reader) }
        }
    }

    /// Both are `ScanResult` in Java; generated bindings use the Swift names.
    @Test func generatedBindingsNameBothScanResults() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        for (path, source) in [
            ("android/bluetooth/le/ScanResult.aidl", "package android.bluetooth.le; parcelable ScanResult;"),
            ("android/net/wifi/ScanResult.aidl", "package android.net.wifi; parcelable ScanResult;"),
            ("demo/IWifiScanner.aidl", """
                package demo;
                import android.net.wifi.ScanResult;
                interface IWifiScanner {
                    List<ScanResult> results();
                }

                """),
            ("demo/IBluetoothScanner.aidl", """
                package demo;
                import android.bluetooth.le.ScanResult;
                interface IBluetoothScanner {
                    @nullable ScanResult last();
                }

                """),
        ] {
            let file = root.appendingPathComponent(path)
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try source.write(to: file, atomically: true, encoding: .utf8)
        }
        func generate(_ name: String) throws -> String {
            try AIDLCompiler().compile(
                sourcePath: root.appendingPathComponent("demo/\(name).aidl").path, includePaths: [root.path],
                frameworkParcelables: true
            )
        }
        let wifi = try generate("IWifiScanner")
        #expect(wifi.contains("[`WifiScanResult`]") && !wifi.contains("`ScanResult`"))
        let bluetooth = try generate("IBluetoothScanner")
        #expect(bluetooth.contains("`BluetoothLeScanResult`?") && !bluetooth.contains("`ScanResult`"))
    }
}
