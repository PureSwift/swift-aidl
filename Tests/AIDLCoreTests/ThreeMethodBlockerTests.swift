import Binder
import Testing
@testable import AndroidFramework

/// The parcelables that each blocked three client methods, against their
/// Java `writeToParcel` layouts.
@Suite struct ThreeMethodBlockerTests {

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

    @Test func fingerprint() throws {
        try Self.check(Fingerprint(name: "Finger 1", biometricId: 4, deviceId: 0x1_0000_0001, groupId: 10)) {
            $0.append("Finger 1"); $0.append(Int32(4)); $0.append(Int64(0x1_0000_0001)); $0.append(Int32(10))
        }
    }

    @Test func temperature() throws {
        try Self.check(Temperature(value: 36.5, type: 3, name: "skin", status: 1)) {
            $0.appendFloat(36.5); $0.append(Int32(3)); $0.append("skin"); $0.append(Int32(1))
        }
    }

    @Test func resolverTarget() throws {
        let target = ResolverTarget(recencyScore: 0.5, timeSpentScore: 0.25, launchScore: 1, chooserScore: 0, selectProbability: 0.75)
        try Self.check(target) { for score: Float in [0.5, 0.25, 1, 0, 0.75] { $0.appendFloat(score) } }
    }

    @Test func hotwordRejectedResult() throws {
        try Self.check(HotwordRejectedResult(confidenceLevel: 2)) { $0.append(Int32(2)) }
    }

    @Test func faceSensorPropertiesInternal() throws {
        let properties = SensorPropertiesInternal(
            sensorId: 1, sensorStrength: 2, maxEnrollmentsPerUser: 1, resetLockoutRequiresHardwareAuthToken: true
        )
        let face = FaceSensorPropertiesInternal(
            properties: properties, sensorType: 2, supportsFaceDetection: true, supportsSelfIllumination: false
        )
        try Self.check(face) {
            try properties.write(to: &$0)
            $0.append(Int32(2)); $0.append(true); $0.append(false)
        }
    }

    @Test func nanoAppMessageAddsReliabilityInAndroid15() throws {
        var message = NanoAppMessage(nanoAppId: 0x476F_6F67_6C00_0001, isBroadcast: true, messageType: 7, messageBody: [1, 2, 3])
        func head(_ parcel: inout Parcel) {
            parcel.append(Int64(0x476F_6F67_6C00_0001)); parcel.append(Int32(1)); parcel.append(Int32(7))
            parcel.append(Int32(3)); parcel.append(bytes: [1, 2, 3])
        }
        try Self.check(message, on: .android14) { head(&$0) }
        message.isReliable = true
        message.messageSequenceNumber = 42
        try Self.check(message, on: .android15) { head(&$0); $0.append(Int32(1)); $0.append(Int32(42)) }

        // The body's own length must match the one before it.
        let parcel = Parcel(bytes: {
            var parcel = Parcel()
            parcel.append(Int64(1)); parcel.append(Int32(0)); parcel.append(Int32(0))
            parcel.append(Int32(4)); parcel.append(bytes: [1, 2, 3])
            return parcel.bytes
        }())
        var reader = parcel.reader()
        try AndroidRelease.$scoped.withValue(.android14) { () throws in
            #expect(throws: ParcelError.self) { try NanoAppMessage(from: &reader) }
        }
    }

    @Test func keyboardLayoutAddsLayoutTypeInAndroid14() throws {
        var layout = KeyboardLayout(
            descriptor: "com.example/.Layouts/us", label: "English (US)", collection: "Example", priority: 1,
            locales: LocaleList("en-US"), vendorId: 0x18D1, productId: 0x4E11
        )
        func head(_ parcel: inout Parcel) throws {
            parcel.append("com.example/.Layouts/us"); parcel.append("English (US)"); parcel.append("Example")
            parcel.append(Int32(1)); try LocaleList("en-US").write(to: &parcel)
        }
        try Self.check(layout, on: .android13) { try head(&$0); $0.append(Int32(0x18D1)); $0.append(Int32(0x4E11)) }
        layout.layoutType = 1
        try Self.check(layout, on: .android14) {
            try head(&$0); $0.append(Int32(1)); $0.append(Int32(0x18D1)); $0.append(Int32(0x4E11))
        }
    }

    @Test func storageStatsAcrossReleases() throws {
        var stats = StorageStats(codeBytes: 1, dataBytes: 2, cacheBytes: 3)
        try Self.check(stats, on: .android11) { for size: Int64 in [1, 2, 3] { $0.append(size) } }
        stats.externalCacheBytes = 4
        try Self.check(stats, on: .android12) { for size: Int64 in [1, 2, 3, 4] { $0.append(size) } }
        stats.dexoptBytes = 5; stats.refProfBytes = 6; stats.curProfBytes = 7
        stats.apkBytes = 8; stats.libBytes = 9; stats.dmBytes = 10
        try Self.check(stats, on: .android15) { for size: Int64 in [1, 2, 3, 5, 6, 7, 8, 9, 10, 4] { $0.append(size) } }
        stats.packageName = "com.example"; stats.userHandle = 10; stats.uid = 10_123
        try Self.check(stats, on: .android16) {
            $0.appendString8("com.example"); $0.append(Int32(10)); $0.append(Int32(10_123))
            for size: Int64 in [1, 2, 3, 5, 6, 7, 8, 9, 10, 4] { $0.append(size) }
        }
    }

    @Test func conditionAddsSourceInAndroid15() throws {
        var condition = Condition(
            id: "condition://android/schedule?days=1", summary: "Until 7 AM", line1: "Schedule", line2: nil,
            icon: 0x0108_0001, state: .true, flags: 1
        )
        func head(_ parcel: inout Parcel) {
            parcel.append("android.net.Uri$StringUri"); parcel.append(Int32(1))
            parcel.appendString8("condition://android/schedule?days=1")
            parcel.append("Until 7 AM"); parcel.append("Schedule"); parcel.appendNullString()
            parcel.append(Int32(0x0108_0001)); parcel.append(Int32(1))
        }
        try Self.check(condition, on: .android14) { head(&$0); $0.append(Int32(1)) }
        condition.source = 2
        try Self.check(condition, on: .android15) { head(&$0); $0.append(Int32(2)); $0.append(Int32(1)) }
        try Self.check(Condition(id: nil, summary: nil, state: .false), on: .android14) {
            $0.appendNullString(); $0.appendNullString(); $0.appendNullString(); $0.appendNullString()
            for value: Int32 in [0, 0, 0] { $0.append(value) }
        }
    }

    @Test func conditionReadsAnyUriSubclass() throws {
        var parcel = Parcel()
        parcel.append("android.net.Uri$HierarchicalUri"); parcel.append(Int32(3)); parcel.appendString8("condition://a")
        parcel.appendNullString(); parcel.appendNullString(); parcel.appendNullString()
        for value: Int32 in [0, 2, 0] { parcel.append(value) }
        var reader = parcel.reader()
        try AndroidRelease.$scoped.withValue(.android14) { () throws in
            #expect(try Condition(from: &reader) == Condition(id: "condition://a", summary: nil, state: .unknown))
        }

        parcel = Parcel()
        parcel.append("android.content.Intent")
        reader = parcel.reader()
        #expect(throws: ParcelableClassError.self) { try Condition(from: &reader) }
    }
}
