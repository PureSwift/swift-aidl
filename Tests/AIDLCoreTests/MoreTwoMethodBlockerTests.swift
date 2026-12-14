import Binder
import Testing
@testable import AndroidFramework

/// More parcelables that each blocked two client methods, against their Java
/// `writeToParcel` layouts.
@Suite struct MoreTwoMethodBlockerTests {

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

    @Test func gameState() throws {
        try Self.check(GameState(isLoading: true, mode: 4, label: 7)) {
            for value: Int32 in [1, 4, 7, -1] { $0.append(value) }
        }
    }

    @Test func remoteLockscreenValidationResult() throws {
        try Self.check(RemoteLockscreenValidationResult(resultCode: 3, timeoutMillis: 30_000)) {
            $0.append(Int32(3)); $0.append(Int64(30_000))
        }
    }

    @Test func sessionContexts() throws {
        let extras = Bundle(["key": .int(1)])
        try Self.check(
            AppPredictionContext(uiSurface: "home", predictedTargetCount: 5, packageName: "com.example", extras: extras)
        ) {
            $0.append("home"); $0.append(Int32(5)); $0.append("com.example"); try extras.write(to: &$0)
        }
        try Self.check(SmartspaceConfig(uiSurface: "lockscreen", smartspaceTargetCount: 2, packageName: "com.example")) {
            $0.append("lockscreen"); $0.append(Int32(2)); $0.append("com.example"); $0.append(Int32(-1))
        }
        try Self.check(SearchContext(resultTypes: 3, timeoutMillis: 200, extras: extras)) {
            $0.append(Int32(3)); $0.append(Int32(200)); $0.appendNullString(); try extras.write(to: &$0)
        }
    }

    @Test func searchTargetEvent() throws {
        try Self.check(SearchTargetEvent(targetIds: ["a", "b"], location: "list", action: 3, flags: 1)) {
            $0.append(Int32(2)); $0.append("a"); $0.append("b")
            $0.append("list"); $0.append(Int32(3)); $0.append(Int32(1))
        }
    }

    @Test func selectionsRequest() throws {
        try Self.check(SelectionsRequest(taskId: 9, interestPoint: Point(x: 10, y: 20))) {
            for value: Int32 in [9, 1, 10, 20, -1] { $0.append(value) }
        }
        try Self.check(SelectionsRequest(taskId: 9)) { for value: Int32 in [9, 0, -1] { $0.append(value) } }
    }

    @Test func biometricSourceType() throws {
        for (type, name) in [(BiometricSourceType.fingerprint, "FINGERPRINT"), (.face, "FACE"), (.iris, "IRIS")] {
            try Self.check(type) { $0.append(name) }
        }
        var parcel = Parcel()
        parcel.append("VOICE")
        var reader = parcel.reader()
        #expect(throws: BiometricSourceTypeError.unknownName("VOICE")) { try BiometricSourceType(from: &reader) }
    }

    @Test func hubMessages() throws {
        let message = HubMessage(
            messageType: 2, messageBody: [1, 2, 3, 4, 5], isResponseRequired: true, messageSequenceNumber: 8
        )
        try Self.check(message) {
            $0.append(Int32(2)); $0.append(Int32(5)); $0.append(bytes: [1, 2, 3, 4, 5])
            $0.append(Int32(1)); $0.append(Int32(8))
        }
        try Self.check(ContextHubMessage(messageType: 1, version: 4, data: [9, 8])) {
            $0.append(Int32(1)); $0.append(Int32(4)); $0.append(Int32(2)); $0.append(bytes: [9, 8])
        }
        var parcel = Parcel()
        for value: Int32 in [1, 4, 3] { parcel.append(value) }
        parcel.append(bytes: [9, 8])
        var reader = parcel.reader()
        #expect(throws: (any Error).self) { try ContextHubMessage(from: &reader) }
    }

    @Test func virtualKeyEventAddsTimeInAndroid14() throws {
        try Self.check(VirtualKeyEvent(action: 1, keyCode: 66), on: .android13) {
            $0.append(Int32(1)); $0.append(Int32(66))
        }
        try Self.check(VirtualKeyEvent(action: 0, keyCode: 66, eventTimeNanos: 7_000), on: .android14) {
            $0.append(Int32(0)); $0.append(Int32(66)); $0.append(Int64(7_000))
        }
    }

    @Test func networkKey() throws {
        try Self.check(NetworkKey.wifi(WifiKey(ssid: "\"Home\"", bssid: "01:23:45:67:89:ab"))) {
            $0.append(Int32(1)); $0.append("\"Home\""); $0.append("01:23:45:67:89:ab")
        }
        var parcel = Parcel()
        parcel.append(Int32(2))
        var reader = parcel.reader()
        #expect(throws: NetworkKeyError.unknownType(2)) { try NetworkKey(from: &reader) }
    }

    @Test func networkScorerAppData() throws {
        let service = ComponentName(packageName: "com.example", className: "com.example.Scorer")
        try Self.check(NetworkScorerAppData(packageUid: 10_001, recommendationService: service)) {
            $0.append(Int32(10_001)); $0.append("com.example"); $0.append("com.example.Scorer")
            $0.appendNullString(); $0.appendNullString(); $0.appendNullString()
        }
        let full = NetworkScorerAppData(
            packageUid: 10_001, recommendationService: service, recommendationServiceLabel: "Scorer",
            enableUseOpenWifiActivity: service, networkAvailableNotificationChannelId: "wifi"
        )
        try Self.check(full) {
            $0.append(Int32(10_001)); $0.append("com.example"); $0.append("com.example.Scorer"); $0.append("Scorer")
            $0.append("com.example"); $0.append("com.example.Scorer"); $0.append("wifi")
        }
    }

    @Test func interfaceConfiguration() throws {
        let address = LinkAddress(address: [192, 168, 0, 2], prefixLength: 24)
        let configuration = InterfaceConfiguration(
            hardwareAddress: "01:23:45:67:89:ab", linkAddress: address, flags: ["up", "multicast"]
        )
        try Self.check(configuration) {
            $0.append("01:23:45:67:89:ab"); $0.append(Int32(1))
            $0.append("android.net.LinkAddress"); try address.write(to: &$0)
            $0.append(Int32(2)); $0.append("up"); $0.append("multicast")
        }
        try Self.check(InterfaceConfiguration()) {
            $0.appendNullString(); $0.append(Int32(0)); $0.append(Int32(0))
        }
    }

    @Test func voiceServiceTypes() throws {
        try Self.check(HotwordDetectionServiceFailure(errorCode: 4, errorMessage: "timed out")) {
            $0.append(Int32(4)); $0.appendString8("timed out")
        }
        try Self.check(VisualQueryDetectionServiceFailure(errorCode: 5, errorMessage: "died")) {
            $0.append(Int32(5)); $0.appendString8("died")
        }
        try Self.check(VisualQueryAttentionResult(interactionIntention: 1, engagementLevel: 80)) {
            $0.append(Int32(1)); $0.append(Int32(80))
        }
        try Self.check(
            VisualQueryDetectedResult(partialQuery: "what is", speakerId: 2, accessibilityDetectionData: [1, 2, 3])
        ) {
            $0.append("what is"); $0.append(Int32(2)); $0.append(bytes: [1, 2, 3])
        }
        try Self.check(VisualQueryDetectedResult(partialQuery: "")) {
            $0.append(""); $0.append(Int32(0)); $0.append(Int32(-1))
        }
    }

    @Test func walletServiceEventListenerRequest() throws {
        try Self.check(WalletServiceEventListenerRequest(listenerId: "listener")) { $0.append("listener") }
    }

    @Test func dataShareRequest() throws {
        try Self.check(DataShareRequest(packageName: "com.example", mimeType: "text/plain")) {
            $0.append(Int32(0)); $0.append("com.example"); $0.append("text/plain")
        }
        let locus = LocusId("chat")
        try Self.check(DataShareRequest(packageName: "com.example", locusId: locus, mimeType: "text/plain")) {
            $0.append(Int32(2)); $0.append("com.example")
            $0.append(Int32(1)); try locus.write(to: &$0); $0.append("text/plain")
        }
    }

    @Test func dataRemovalRequestAcrossReleases() throws {
        try Self.check(DataRemovalRequest(packageName: "com.example")) {
            $0.append("com.example"); $0.append(true)
        }
        let locus = LocusId("chat")
        let request = DataRemovalRequest(
            packageName: "com.example", locusIdRequests: [.init(locusId: locus, flags: 1), .init(locusId: nil)]
        )
        // The class name and the locus id, whose length comes first from Android 13.
        var body = Parcel()
        body.append("android.content.LocusId"); try locus.write(to: &body)
        for release in [AndroidRelease.android12, .android13] {
            try Self.check(request, on: release) {
                $0.append("com.example"); $0.append(false); $0.append(Int32(2))
                $0.append(Int32(4))
                if release >= .android13 { $0.append(Int32(body.bytes.count)) }
                $0.append("android.content.LocusId"); try locus.write(to: &$0)
                $0.append(Int32(1))
                $0.append(Int32(-1)); $0.append(Int32(0))
            }
        }
    }

    @Test func instantAppRequestInfo() throws {
        let intent = Intent(action: "android.intent.action.VIEW")
        let user = UserHandle(identifier: 10)
        try Self.check(InstantAppRequestInfo(intent: intent, userHandle: user, token: "token")) {
            $0.append(Int32(0)); $0.append(Int32(1)); try intent.write(to: &$0)
            $0.append(Int32(1)); $0.append(Int32(10)); $0.append("token")
        }
        let digests = InstantAppRequestInfo(
            intent: intent, hostDigestPrefix: [5, 6], userHandle: user, isRequesterInstantApp: true, token: "token"
        )
        try Self.check(digests) {
            $0.append(Int32(0xA)); $0.append(Int32(1)); try intent.write(to: &$0)
            for value: Int32 in [2, 5, 6, 1, 10] { $0.append(value) }
            $0.append("token")
        }
    }

    @Test func notificationListenerFilterAcrossReleases() throws {
        let package = VersionedPackage(packageName: "com.example", versionCode: 10_001)
        let filter = NotificationListenerFilter(allowedNotificationTypes: 6, disallowedPackages: [package])
        var body = Parcel()
        body.append("android.content.pm.VersionedPackage"); try package.write(to: &body)
        for release in [AndroidRelease.android12, .android13] {
            try Self.check(filter, on: release) {
                $0.append(Int32(6)); $0.append(Int32(1)); $0.append(Int32(4))
                if release >= .android13 { $0.append(Int32(body.bytes.count)) }
                $0.append("android.content.pm.VersionedPackage"); try package.write(to: &$0)
            }
        }
        try Self.check(NotificationListenerFilter()) { $0.append(Int32(15)); $0.append(Int32(0)) }
    }

    @Test func observingDevicePresenceRequest() throws {
        try Self.check(ObservingDevicePresenceRequest(associationId: 3)) {
            $0.append(Int32(3)); $0.append(Int32(0))
        }
        let uuid = ParcelUuid(mostSignificantBits: 1, leastSignificantBits: 2)
        try Self.check(ObservingDevicePresenceRequest(uuid: uuid)) {
            $0.append(Int32(-1)); $0.append(Int32(1)); $0.append(Int64(1)); $0.append(Int64(2))
        }
    }
}
