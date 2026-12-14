import Binder
import Testing
@testable import AndroidFramework

/// `ContentCaptureOptions`, `FaceAuthenticateOptions` and
/// `BluetoothHeadsetClientCall` against their Java `writeToParcel` layouts.
@Suite struct ContentCaptureFaceHeadsetTests {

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

    @Test func liteContentCaptureOptionsCarryOnlyTheLoggingLevel() throws {
        try Self.check(ContentCaptureOptions(loggingLevel: 2, settings: nil), on: .android16) {
            $0.append(true); $0.append(Int32(2))
        }
    }

    @Test func contentCaptureOptionsAcrossReleases() throws {
        let component = ComponentName(packageName: "com.example", className: "com.example.Main")
        var settings = ContentCaptureOptions.Settings(
            maxBufferSize: 500, idleFlushingFrequencyMs: 5_000, textChangeFlushingFrequencyMs: 1_000,
            logHistorySize: 10, allowedComponents: [component]
        )
        func head(_ parcel: inout Parcel) {
            parcel.append(false); parcel.append(Int32(1))
            for value: Int32 in [500, 5_000, 1_000, 10] { parcel.append(value) }
        }
        func components(_ parcel: inout Parcel) throws { try parcel.appendParcelableList([component]) }
        try Self.check(ContentCaptureOptions(loggingLevel: 1, settings: settings), on: .android13) {
            head(&$0); try components(&$0)
        }
        settings.disableFlushForViewTreeAppearing = true
        try Self.check(ContentCaptureOptions(loggingLevel: 1, settings: settings), on: .android14) {
            head(&$0); $0.append(true); try components(&$0)
        }
        settings.enableReceiver = false
        settings.contentProtection = .init(
            enableReceiver: true, bufferSize: 150, requiredGroups: [["password"]],
            optionalGroups: [["bank", "card"], []], optionalGroupsThreshold: 1
        )
        settings.allowedComponents = nil
        try Self.check(ContentCaptureOptions(loggingLevel: 1, settings: settings), on: .android15) {
            head(&$0); $0.append(true); $0.append(false)
            $0.append(true); $0.append(Int32(150))
            $0.append(Int32(1)); $0.appendStringArray(["password"])
            $0.append(Int32(2)); $0.appendStringArray(["bank", "card"]); $0.appendStringArray([])
            $0.append(Int32(1))
            $0.append(Int32(-1))
        }
    }

    @Test func faceAuthenticateOptionsAddsMandatoryBiometricsInAndroid16() throws {
        let options = FaceAuthenticateOptions(
            userId: 10, sensorId: 0, displayState: 1, authenticateReason: 1, wakeReason: 1,
            opPackageName: "com.android.systemui", attributionTag: "face", isMandatoryBiometrics: true
        )
        func body(_ parcel: inout Parcel) {
            for value: Int32 in [10, 0, 1, 1, 1] { parcel.append(value) }
            parcel.append("com.android.systemui"); parcel.append("face")
        }
        try Self.check(options, on: .android16) { $0.append(Int32(0xC0)); body(&$0) }
        var older = options
        older.isMandatoryBiometrics = false
        try Self.check(older, on: .android14) { $0.append(Int32(0x40)); body(&$0) }
        try Self.check(FaceAuthenticateOptions(), on: .android15) {
            for value: Int32 in [0, 0, -1, 0, 0, 0] { $0.append(value) }
            $0.append("")
        }
    }

    @Test func bluetoothHeadsetClientCallWritesTheDeviceInlineFromAndroid16() throws {
        let device = BluetoothDevice(address: "00:11:22:AA:BB:CC")
        let uuid = try ParcelUuid(javaString: "0000111e-0000-1000-8000-00805f9b34fb")
        let call = BluetoothHeadsetClientCall(
            device: device, id: 1, uuid: uuid, state: .incoming, number: "+15550100", isInBandRing: true
        )
        func tail(_ parcel: inout Parcel) {
            parcel.append(Int32(1)); parcel.append("0000111e-0000-1000-8000-00805f9b34fb")
            parcel.append(Int32(4)); parcel.append("+15550100")
            for value: Int32 in [0, 0, 1] { parcel.append(value) }
        }
        try Self.check(call, on: .android15) { try $0.appendParcelable(device); tail(&$0) }
        try Self.check(call, on: .android16) { try device.write(to: &$0); tail(&$0) }
        var noDevice = call
        noDevice.device = nil
        try AndroidRelease.$scoped.withValue(.android16) { () throws in
            var parcel = Parcel()
            #expect(throws: BluetoothHeadsetClientCallError.missingDevice) { try noDevice.write(to: &parcel) }
        }
    }
}
