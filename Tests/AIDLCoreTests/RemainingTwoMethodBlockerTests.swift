import Binder
import Testing
@testable import AndroidFramework

/// Parcelables that each blocked two client methods, from across the
/// framework, against their Java `writeToParcel` layouts.
@Suite struct RemainingTwoMethodBlockerTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on release: AndroidRelease = .android16, expected: (inout Parcel) throws -> Void
    ) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in
            var expectedParcel = Parcel()
            try expected(&expectedParcel)
            var parcel = Parcel()
            try value.write(to: &parcel)
            #expect(parcel == expectedParcel, "\(T.self) on \(release)")
            var reader = parcel.reader()
            #expect(try T(from: &reader) == value, "\(T.self) on \(release)")
            #expect(reader.isAtEnd)
        }
    }

    private static func ints(_ values: [Int32], to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func longs(_ values: [Int64], to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    /// `TextUtils.writeToParcel` of plain text.
    private static func text(_ value: String?, to parcel: inout Parcel) {
        parcel.append(Int32(1)); parcel.appendString8(value)
    }

    private static let extras = Bundle(["key": .int(1)])
    private static let bitmap = Bitmap(colorType: 4, width: 1, height: 1, rowBytes: 4, pixels: .bytes([1, 2, 3, 4]))

    @Test func localeConfig() throws {
        try Self.check(LocaleConfig(locales: LocaleList("en-US,fr"))) {
            Self.ints([0, 1], to: &$0); $0.appendString8("en-US,fr")
        }
        try Self.check(LocaleConfig(status: 2, locales: nil), on: .android14) { Self.ints([2, 0], to: &$0) }
    }

    @Test func appTargetEvent() throws {
        let target = AppTarget(
            id: AppTargetId(id: "app"), content: .package("com.example", userId: 10), className: ".Main", rank: 3
        )
        try Self.check(AppTargetEvent(target: target, launchLocation: "home", action: 1)) {
            $0.append("android.app.prediction.AppTarget")
            $0.append(Int32(1)); $0.append("app")
            $0.append(Int32(0)); $0.append("com.example"); $0.append(Int32(10))
            $0.append(".Main"); $0.append(Int32(3))
            $0.append("home"); $0.append(Int32(1))
        }
        try Self.check(AppTargetEvent(target: nil, action: 2)) {
            $0.appendNullString(); $0.appendNullString(); $0.append(Int32(2))
        }
    }

    @Test func appTargetOfShortcutHasNoPackage() throws {
        let shortcut = ShortcutInfo(userId: 10, id: "compose", packageName: "com.example")
        try Self.check(AppTarget(id: nil, content: .shortcut(shortcut), rank: 1)) {
            Self.ints([0, 1], to: &$0); try shortcut.write(to: &$0)
            $0.appendNullString(); $0.append(Int32(1))
        }
    }

    @Test func classificationsRequest() throws {
        let selections = [ContentSelection(id: "a", extras: Self.extras), ContentSelection(id: "b")]
        try Self.check(ClassificationsRequest(selections: selections)) {
            Self.ints([2, 1], to: &$0); $0.append("a"); try Self.extras.write(to: &$0)
            $0.append(Int32(1)); $0.append("b"); $0.append(Int32(-1))
            $0.append(Int32(-1))
        }
    }

    @Test func manualTimeSuggestionAcrossReleases() throws {
        let time = UnixEpochTime(elapsedRealtimeMillis: 1_000, unixEpochTimeMillis: 1_700_000_000_000)
        let suggestion = ManualTimeSuggestion(unixEpochTime: time, debugInfo: ["settings"])
        for release: AndroidRelease in [.android11, .android13] {
            try Self.check(suggestion, on: release) {
                $0.append("android.os.TimestampedValue"); $0.append(Int64(1_000))
                $0.append(Int32(6)); $0.append(Int64(1_700_000_000_000))
                Self.ints([1, 0], to: &$0); $0.append("settings")
            }
        }
        for release: AndroidRelease in [.android14, .android16] {
            try Self.check(suggestion, on: release) {
                $0.append("android.app.time.UnixEpochTime"); Self.longs([1_000, 1_700_000_000_000], to: &$0)
                Self.ints([1, 0], to: &$0); $0.append("settings")
            }
        }
        try Self.check(ManualTimeSuggestion(unixEpochTime: time)) {
            $0.append("android.app.time.UnixEpochTime"); Self.longs([1_000, 1_700_000_000_000], to: &$0)
            $0.append(Int32(-1))
        }
    }

    @Test func cinematicEffectRequest() throws {
        for release: AndroidRelease in [.android13, .android16] {
            try Self.check(CinematicEffectRequest(taskId: "task", bitmap: Self.bitmap), on: release) {
                $0.append("task"); try Self.bitmap.write(to: &$0)
            }
        }
    }

    @Test func cinematicEffectResponse() throws {
        let mesh = TexturedMesh(bitmap: Self.bitmap, indices: [0, 1, 2], vertices: [0.5, 1])
        let camera = CameraAttributes(
            cameraOrbitYawDegrees: 1, cameraOrbitPitchDegrees: 2, dollyDistanceInWorldSpace: 3, verticalFovDegrees: 4,
            frustumNearInWorldSpace: 5, frustumFarInWorldSpace: 6, anchorPointInWorldSpace: [7, 8, 9],
            anchorPointInOutputUvSpace: [0.5, 0.5]
        )
        let response = CinematicEffectResponse(
            statusCode: 1, taskId: "task", imageContentType: 2, texturedMeshes: [mesh], startKeyFrame: camera
        )
        try Self.check(response) {
            $0.append(Int32(1)); $0.append("task"); $0.append(Int32(2))
            Self.ints([1, 1], to: &$0)  // one mesh, present
            Self.ints([1, 1, 1], to: &$0); try Self.bitmap.write(to: &$0)
            // A blob of 28 bytes, in place: 3 indices and 2 vertices, each behind its count.
            Self.ints([28, 0, 3, 0, 1, 2, 2], to: &$0); $0.appendFloat(0.5); $0.appendFloat(1)
            $0.append(Int32(1))
            for value: Float in [1, 2, 3, 4, 5, 6] { $0.appendFloat(value) }
            $0.append(Int32(3)); for value: Float in [7, 8, 9] { $0.appendFloat(value) }
            $0.append(Int32(2)); for value: Float in [0.5, 0.5] { $0.appendFloat(value) }
            $0.append(Int32(0))
        }
    }

    @Test func conversationChannel() throws {
        let shortcut = ShortcutInfo(userId: 0, id: "ada", packageName: "com.example")
        let channel = NotificationChannel(id: "messages", name: "Messages", importance: 3)
        let group = NotificationChannelGroup(id: "chats", name: "Chats")
        let icon = Icon(.uri("content://icon"))
        let status = ConversationStatus(id: "game", activity: 6, availability: 0, description: "Playing", icon: icon)
        let conversation = ConversationChannel(
            shortcutInfo: shortcut, uid: 10_001, notificationChannel: channel, notificationChannelGroup: group,
            lastEventTimestamp: 5, hasActiveNotifications: true, statuses: [status]
        )
        for release: AndroidRelease in [.android12, .android16] {
            try Self.check(conversation, on: release) {
                $0.append("android.content.pm.ShortcutInfo"); try shortcut.write(to: &$0)
                $0.append(Int32(10_001))
                $0.append("android.app.NotificationChannel"); try channel.write(to: &$0)
                $0.append("android.app.NotificationChannelGroup"); try group.write(to: &$0)
                $0.append(Int64(5)); Self.ints([1, 0, 1], to: &$0)
                $0.append("android.app.people.ConversationStatus")
                $0.append("game"); Self.ints([6, 0], to: &$0); Self.text("Playing", to: &$0)
                $0.append("android.graphics.drawable.Icon"); try icon.write(to: &$0)
                Self.longs([-1, -1], to: &$0)
            }
        }
    }

    @Test func activityPolicyExemption() throws {
        let component = ComponentName(packageName: "com.example", className: ".Main")
        try Self.check(ActivityPolicyExemption(componentName: component, displayId: 2)) {
            $0.append(Int32(1)); $0.append("com.example"); $0.append(".Main"); Self.ints([-1, 2], to: &$0)
        }
        try Self.check(ActivityPolicyExemption(packageName: "com.example")) {
            $0.append(Int32(0)); $0.appendString8("com.example"); $0.append(Int32(-1))
        }
    }

    @Test func virtualDeviceAcrossReleases() throws {
        try Self.check(VirtualDevice(id: 3, name: "laptop"), on: .android14) {
            $0.append(Int32(3)); $0.appendString8("laptop")
        }
        let binder = BinderStub(descriptor: "android.companion.virtual.IVirtualDevice")
        let device = VirtualDevice(
            virtualDevice: BinderToken(binder), id: 3, persistentId: "companion:1", name: "laptop", displayName: "Laptop"
        )
        for release: AndroidRelease in [.android15, .android16] {
            try Self.check(device, on: release) {
                $0.appendStrongBinder(binder); $0.append(Int32(3)); $0.appendString8("companion:1")
                $0.appendString8("laptop"); Self.text("Laptop", to: &$0)
            }
        }
    }

    @Test func syncStatusInfo() throws {
        var status = SyncStatusInfo(authorityId: 7)
        status.totalStats.totalElapsedTime = 100
        status.totalStats.syncCount = 1
        status.totalStats.pollCount = 2
        status.totalStats.otherCount = 3
        status.totalStats.localCount = 4
        status.totalStats.userCount = 5
        status.totalStats.periodicCount = 6
        status.totalStats.feedCount = 7
        status.totalStats.failureCount = 8
        status.totalStats.cancelCount = 9
        status.todayStats = status.totalStats
        status.yesterdayStats.syncCount = 11
        status.lastTodayResetTime = 12
        status.lastSuccessTime = 13
        status.lastSuccessSource = 1
        status.lastFailureTime = 14
        status.lastFailureSource = 2
        status.lastFailureMessage = "timeout"
        status.initialFailureTime = 15
        status.isPending = true
        status.lastEvents = [.init(time: 16, message: "started")]
        status.lastSuccessTimesBySource = [1, 2, 3, 4, 5, 6]
        try Self.check(status) {
            Self.ints([6, 7], to: &$0); $0.append(Int64(100)); Self.ints([1, 2, 3, 4, 5], to: &$0)
            $0.append(Int64(13)); $0.append(Int32(1)); $0.append(Int64(14)); $0.append(Int32(2)); $0.append("timeout")
            $0.append(Int64(15)); Self.ints([1, 0, -1], to: &$0)
            $0.append(Int32(1)); $0.append(Int64(16)); $0.append("started")
            Self.ints([6, 7, 8, 9], to: &$0); $0.append(Int64(12))
            $0.append(Int64(100)); Self.ints([1, 2, 3, 4, 5, 6, 7, 8, 9], to: &$0)
            $0.append(Int64(0)); Self.ints([11, 0, 0, 0, 0, 0, 0, 0, 0], to: &$0)
            $0.append(Int32(6)); Self.longs([1, 2, 3, 4, 5, 6], to: &$0)
            $0.append(Int32(6)); Self.longs([0, 0, 0, 0, 0, 0], to: &$0)
        }
        status.periodicSyncTimes = [20, 21]
        status.lastFailureTimesBySource = [1]
        var parcel = Parcel()
        #expect(throws: (any Error).self) { try status.write(to: &parcel) }
        var old = Parcel()
        old.append(Int32(5))
        var reader = old.reader()
        #expect(throws: SyncStatusInfoError.unsupportedVersion(5)) { try SyncStatusInfo(from: &reader) }
    }

    @Test func credentialProviderInfoAcrossReleases() throws {
        let service = ServiceInfo()
        var info = CredentialProviderInfo(
            serviceInfo: service, isSystemProvider: true, capabilities: ["password"], isEnabled: true,
            settingsSubtitle: "Signed in"
        )
        try Self.check(info, on: .android14) {
            $0.append(Int32(1)); try service.write(to: &$0)
            Self.ints([1, 1, 0], to: &$0); Self.text(nil, to: &$0); Self.text("Signed in", to: &$0)
            $0.append(Int32(1)); $0.append("password")
        }
        info.settingsActivity = ".Settings"
        for release: AndroidRelease in [.android15, .android16] {
            try Self.check(info, on: release) {
                $0.append(Int32(1)); try service.write(to: &$0)
                Self.ints([1, 1], to: &$0); $0.append("password")
                Self.ints([1, 0], to: &$0); Self.text(nil, to: &$0); Self.text("Signed in", to: &$0)
                Self.text(".Settings", to: &$0)
            }
        }
    }

    @Test func getCredentialResponse() throws {
        try Self.check(GetCredentialResponse(credential: Credential(type: "password", data: Self.extras))) {
            $0.append(Int32(1)); $0.appendString8("password"); try Self.extras.write(to: &$0)
        }
    }

    @Test func geofence() throws {
        try Self.check(GeofenceHardwareRequestParcelable(latitude: 1.5, longitude: -2.5, radius: 100, id: 9)) {
            $0.append(Int32(0)); $0.appendDouble(1.5); $0.appendDouble(-2.5); $0.appendDouble(100)
            Self.ints([4, 7, 30_000, 5_000, 1, 9], to: &$0)
        }
    }

    @Test func programSelector() throws {
        let selector = ProgramSelector(
            programType: 2, primaryId: .init(type: 1, value: 101_100), secondaryIds: [.init(type: 2, value: 5)],
            vendorIds: [8]
        )
        try Self.check(selector) {
            Self.ints([2, 1, 1], to: &$0); $0.append(Int64(101_100))
            Self.ints([1, 1, 2], to: &$0); $0.append(Int64(5))
            $0.append(Int32(1)); $0.append(Int64(8))
        }
    }

    @Test func scoredNetwork() throws {
        let key = NetworkKey.wifi(WifiKey(ssid: "\"home\"", bssid: "00:11:22:aa:bb:cc"))
        let curve = RssiCurve(start: -110, bucketWidth: 10, rssiBuckets: [-20, 0, 20])
        try Self.check(ScoredNetwork(networkKey: key, rssiCurve: curve, isMetered: true)) {
            try key.write(to: &$0)
            Self.ints([1, -110, 10, 3], to: &$0); $0.append(bytes: [236, 0, 20]); $0.append(Int32(25))
            Self.ints([1, -1], to: &$0)
        }
        try Self.check(ScoredNetwork(networkKey: key, rssiCurve: nil)) {
            try key.write(to: &$0); Self.ints([0, 0, -1], to: &$0)
        }
        var parcel = Parcel()
        Self.ints([-110, 10, 4], to: &parcel)
        parcel.append(bytes: [1, 2])
        var reader = parcel.reader()
        #expect(throws: (any Error).self) { try RssiCurve(from: &reader) }
    }

    @Test func parcelableException() throws {
        try Self.check(ParcelableException(causeClassName: "java.io.IOException", message: "No space")) {
            $0.append("java.io.IOException"); $0.append("No space")
        }
    }

    @Test func wifiActivityEnergyInfo() throws {
        let info = WifiActivityEnergyInfo(
            timeSinceBootMillis: 1, stackState: 3, controllerTxDurationMillis: 2, controllerRxDurationMillis: 3,
            controllerScanDurationMillis: 4, controllerIdleDurationMillis: 5
        )
        try Self.check(info) { $0.append(Int64(1)); $0.append(Int32(3)); Self.longs([2, 3, 4, 5], to: &$0) }
    }

    @Test func recommendationInfo() throws {
        let info = RecommendationInfo(
            packageName: "com.example", name: "Example Print", discoveredPrinters: [[192, 168, 0, 2]],
            recommendsMultiVendorService: true
        )
        try Self.check(info) {
            Self.text("com.example", to: &$0); Self.text("Example Print", to: &$0)
            Self.ints([1, 4, 0], to: &$0); $0.appendRaw([192, 168, 0, 2])
            $0.append(Int32(1))
        }
        var parcel = Parcel()
        let invalid = RecommendationInfo(packageName: nil, name: nil, discoveredPrinters: [[1, 2]])
        #expect(throws: (any Error).self) { try invalid.write(to: &parcel) }
    }

    @Test func tileAcrossReleases() throws {
        let icon = Icon(.uri("content://icon"))
        var tile = Tile(icon: icon, state: 1, label: "Wi-Fi", subtitle: "home", stateDescription: "On")
        for release: AndroidRelease in [.android11, .android13] {
            try Self.check(tile, on: release) {
                $0.append(Int32(1)); try icon.write(to: &$0); $0.append(Int32(1))
                for label in ["Wi-Fi", "home", nil, "On"] { Self.text(label, to: &$0) }
            }
        }
        try Self.check(tile, on: .android14) {
            $0.append(Int32(1)); try icon.write(to: &$0); Self.ints([0, 1], to: &$0)
            for label in ["Wi-Fi", "home", nil, "On"] { Self.text(label, to: &$0) }
        }
        let intent = BinderStub(descriptor: "android.content.IIntentSender")
        tile.activityLaunchForClick = PendingIntent(target: intent)
        tile.defaultLabel = "Internet"
        for release: AndroidRelease in [.android15, .android16] {
            try Self.check(tile, on: release) {
                $0.append(Int32(1)); try icon.write(to: &$0); $0.append(Int32(1)); $0.appendStrongBinder(intent)
                $0.append(Int32(1))
                for label in ["Wi-Fi", "Internet", "home", nil, "On"] { Self.text(label, to: &$0) }
            }
        }
    }

    @Test func spellCheckerInfo() throws {
        let service = ResolveInfo(.service(ServiceInfo()))
        let info = SpellCheckerInfo(
            labelResourceId: 5, id: "com.example/.Speller", service: service,
            subtypes: [SpellCheckerSubtype(nameResourceId: 6, locale: "en_US", languageTag: "en-US")]
        )
        for release: AndroidRelease in [.android11, .android16] {
            try Self.check(info, on: release) {
                $0.append(Int32(5)); $0.append("com.example/.Speller"); $0.appendNullString()
                try service.write(to: &$0)
                Self.ints([1, 1, 6], to: &$0); $0.append("en_US"); $0.append("en-US"); $0.append("")
                $0.append(Int32(0))
            }
        }
    }

    @Test func smallTypes() throws {
        try Self.check(PeriodicAdvertisingParameters(includeTxPower: true, interval: 80)) {
            Self.ints([1, 80], to: &$0)
        }
        try Self.check(InstanceId(id: 42)) { $0.append(Int32(42)) }
    }

    @Test func messenger() throws {
        let target = BinderStub(descriptor: "android.os.IMessenger")
        try Self.check(Messenger(target: target)) { $0.appendStrongBinder(target) }
        // Java reads a null target as a null Messenger.
        var parcel = Parcel()
        parcel.appendStrongBinder(nil)
        var reader = parcel.reader()
        #expect(throws: (any Error).self) { try Messenger(from: &reader) }
    }
}
