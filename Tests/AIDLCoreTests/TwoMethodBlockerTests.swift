import Binder
import Testing
@testable import AndroidFramework

/// Parcelables that each blocked two client methods, against their Java
/// `writeToParcel` layouts.
@Suite struct TwoMethodBlockerTests {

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

    @Test func sliceSpec() throws {
        try Self.check(SliceSpec(type: "androidx.slice.LIST", revision: 1)) {
            $0.append("androidx.slice.LIST"); $0.append(Int32(1))
        }
    }

    @Test func times() throws {
        try Self.check(UnixEpochTime(elapsedRealtimeMillis: 5_000, unixEpochTimeMillis: 1_700_000_000_000)) {
            $0.append(Int64(5_000)); $0.append(Int64(1_700_000_000_000))
        }
        try Self.check(ParcelDuration(seconds: -1, nanoseconds: 500_000_000)) {
            $0.append(Int64(-1)); $0.append(Int32(500_000_000))
        }
    }

    @Test func manualTimeZoneSuggestion() throws {
        try Self.check(ManualTimeZoneSuggestion(zoneId: "Europe/London", debugInfo: ["Settings"])) {
            $0.append("Europe/London"); $0.append(Int32(1)); try Bundle.Value.string("Settings").write(to: &$0)
        }
        try Self.check(ManualTimeZoneSuggestion(zoneId: "UTC")) { $0.append("UTC"); $0.append(Int32(-1)) }
        var parcel = Parcel()
        parcel.append("UTC"); parcel.append(Int32(1)); try Bundle.Value.int(1).write(to: &parcel)
        var reader = parcel.reader()
        #expect(throws: ManualTimeZoneSuggestionError.nonStringDebugInfo) { try ManualTimeZoneSuggestion(from: &reader) }
    }

    @Test func syncTypes() throws {
        let adapter = SyncAdapterType(
            authority: "com.android.contacts", accountType: "com.google", userVisible: true, supportsUploading: false,
            isAlwaysSyncable: true, allowParallelSyncs: false, packageName: "com.example.sync"
        )
        try Self.check(adapter) {
            $0.append("com.android.contacts"); $0.append("com.google")
            for value: Int32 in [1, 0, 1, 0] { $0.append(value) }
            $0.appendNullString(); $0.append("com.example.sync")
        }
        let account = Account(name: "user@example.com", type: "com.google")
        try Self.check(SyncInfo(authorityId: 3, account: account, authority: "calendar", startTime: 9_000)) {
            $0.append(Int32(3)); try $0.appendParcelable(account); $0.append("calendar"); $0.append(Int64(9_000))
        }
    }

    @Test func moduleInfoAddsApkPackagesInAndroid15() throws {
        var module = ModuleInfo(name: "Wi-Fi", packageName: "com.android.wifi", isHidden: true, apexModuleName: "wifi")
        func head(_ parcel: inout Parcel) throws {
            try parcel.appendCharSequence("Wi-Fi"); parcel.append("com.android.wifi"); parcel.append(true); parcel.append("wifi")
        }
        try Self.check(module, on: .android14) { try head(&$0) }
        module.apkInApexPackageNames = ["com.android.wifi.resources"]
        try Self.check(module, on: .android15) {
            try head(&$0); $0.append(Int32(1)); $0.append("com.android.wifi.resources")
        }
    }

    @Test func inputDeviceTypes() throws {
        try Self.check(InputDeviceIdentifier(descriptor: "a1b2", vendorId: 0x18D1, productId: 0x5030)) {
            $0.append("a1b2"); $0.append(Int32(0x18D1)); $0.append(Int32(0x5030))
        }
        try Self.check(TouchCalibration(xScale: 2, xyMix: 3, xOffset: 4, yxMix: 5, yScale: 6, yOffset: 7)) {
            for value: Float in [2, 3, 4, 5, 6, 7] { $0.appendFloat(value) }
        }
    }

    @Test func lightAcrossReleases() throws {
        var light = Light(id: 1, ordinal: 2, type: 10_001)
        try Self.check(light, on: .android11) { for value: Int32 in [1, 2, 10_001] { $0.append(value) } }
        light.name = "Player 1"
        light.capabilities = 3
        func body(_ parcel: inout Parcel) {
            parcel.append(Int32(1)); parcel.append("Player 1")
            for value: Int32 in [2, 10_001, 3] { parcel.append(value) }
        }
        try Self.check(light, on: .android12) { body(&$0) }
        try Self.check(light, on: .android14) { body(&$0) }
        light.preferredBrightnessLevels = [0, 128, 255]
        try Self.check(light, on: .android15) {
            body(&$0); for value: Int32 in [3, 0, 128, 255] { $0.append(value) }
        }
    }

    @Test func deviceTypes() throws {
        try Self.check(CoolingDevice(value: 2, type: 2, name: "cpu0")) {
            $0.append(Int64(2)); $0.append(Int32(2)); $0.append("cpu0")
        }
        let disk = DiskInfo(id: "disk:179,0", flags: 1 << 2, size: 64_000_000_000, label: "SD", volumeCount: 1, sysPath: "/sys/mmc")
        try Self.check(disk) {
            $0.append("disk:179,0"); $0.append(Int32(4)); $0.append(Int64(64_000_000_000)); $0.append("SD")
            $0.append(Int32(1)); $0.append("/sys/mmc")
        }
    }

    @Test func textTypes() throws {
        try Self.check(TextInfo(text: "helo", cookie: 7, sequenceNumber: 8)) {
            try $0.appendCharSequence("helo"); $0.append(Int32(7)); $0.append(Int32(8))
        }
        try Self.check(CompletionInfo(id: 1, position: 2, text: "hello")) {
            $0.append(Int64(1)); $0.append(Int32(2)); try $0.appendCharSequence("hello"); try $0.appendCharSequence(nil)
        }
    }
}
