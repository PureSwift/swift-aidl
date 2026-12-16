@testable import AndroidFramework
import Binder
import Testing

/// The `android.os` types of messages, battery statistics, vibrators and
/// storage, against field lists taken from each release's Java
/// `writeToParcel`.
@Suite struct SystemServiceTypeTests {

    /// Writes as `expected` on each release from the one that added the type,
    /// and reads back to what writes the same. On Android 16 it is equal too.
    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, from first: AndroidRelease, sourceLocation: SourceLocation = #_sourceLocation,
        expected: (inout Parcel, AndroidRelease) throws -> Void
    ) throws {
        for release in AndroidRelease.allCases where release >= first {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expectedParcel = Parcel(), parcel = Parcel(), again = Parcel()
                try expected(&expectedParcel, release)
                try value.write(to: &parcel)
                #expect(parcel == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                var reader = expectedParcel.reader()
                let read = try T(from: &reader)
                #expect(reader.isAtEnd, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                try read.write(to: &again)
                #expect(again == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                if release == .android16 { #expect(read == value, sourceLocation: sourceLocation) }
            }
        }
    }

    private static func ints(_ values: Int32..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func longs(_ values: Int64..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func floats(_ values: Float..., to parcel: inout Parcel) {
        for value in values { parcel.append(Int32(bitPattern: value.bitPattern)) }
    }

    /// A `writeFloatArray` or `writeLongArray`.
    private static func array(_ values: [Float], to parcel: inout Parcel) {
        parcel.append(Int32(values.count))
        for value in values { floats(value, to: &parcel) }
    }

    private static func array(_ values: [Int64], to parcel: inout Parcel) {
        parcel.append(Int32(values.count))
        for value in values { parcel.append(value) }
    }

    /// `writeString8`: the byte count, then UTF-8 with a terminator, padded to
    /// four bytes.
    private static func utf8(_ strings: String?..., to parcel: inout Parcel) {
        for string in strings {
            guard let string else {
                parcel.append(Int32(-1))
                continue
            }
            var bytes = Array(string.utf8)
            parcel.append(Int32(bytes.count))
            bytes.append(0)
            while !bytes.count.isMultiple(of: 4) { bytes.append(0) }
            for i in stride(from: 0, to: bytes.count, by: 4) {
                let word = (0 ..< 4).reduce(UInt32(0)) { $0 | UInt32(bytes[i + $1]) << (8 * UInt32($1)) }
                parcel.append(Int32(bitPattern: word))
            }
        }
    }

    private static let controller = BinderStub(descriptor: "controller")
    private static let token = BinderStub(descriptor: "token")

    // MARK: - Messages

    private static let data = Bundle(["key": .string("value")])

    /// ``Message`` is not `Equatable`, so this compares what it writes.
    @Test func message() throws {
        var message = Message(
            what: 1, arg1: 2, arg2: 3, data: Self.data, replyTo: Messenger(target: Self.token))
        message.when = 4
        message.sendingUid = 5
        message.workSourceUid = 6
        for release in AndroidRelease.allCases {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expected = Parcel(), parcel = Parcel(), again = Parcel()
                Self.ints(1, 2, 3, 0, to: &expected)
                expected.append(Int64(4))
                try expected.appendBundle(Self.data)
                expected.appendStrongBinder(Self.token)
                Self.ints(5, 6, to: &expected)
                try message.write(to: &parcel)
                #expect(parcel == expected, "\(release)")
                var reader = expected.reader()
                let read = try Message(from: &reader)
                #expect(reader.isAtEnd)
                try read.write(to: &again)
                #expect(again == expected, "\(release)")
            }
        }
    }

    @Test func messageWithObject() throws {
        let message = Message(what: 1, object: ObjectStub(value: 7))
        var expected = Parcel(), parcel = Parcel()
        Self.ints(1, 0, 0, 1, to: &expected)
        expected.append("com.example.Stub")
        expected.append(Int32(7))
        Self.longs(0, to: &expected)
        // No data, a null binder, and no user IDs.
        expected.append(Int32(-1))
        expected.appendStrongBinder(nil)
        Self.ints(-1, -1, to: &expected)
        try message.write(to: &parcel)
        #expect(parcel == expected)
        var reader = parcel.reader()
        #expect(throws: MessageError.unsupportedObject(className: "com.example.Stub")) {
            try Message(from: &reader)
        }
    }

    private struct ObjectStub: JavaParcelable {
        static var javaClassName: String { "com.example.Stub" }
        var value: Int32

        init(value: Int32) { self.value = value }
        init(from reader: inout Parcel.Reader) throws { value = try reader.readInt32() }
        func write(to parcel: inout Parcel) throws { parcel.append(value) }
    }

    @Test func enforcingUser() throws {
        try Self.check(UserManager.EnforcingUser(userId: 10, restrictionSource: 2), from: .android11) { p, _ in
            Self.ints(10, 2, to: &p)
        }
    }

    // MARK: - Battery and power

    @Test func batteryProperty() throws {
        try Self.check(BatteryProperty(value: 80, stringValue: "SN1"), from: .android11) { p, release in
            p.append(Int64(80))
            if release >= .android15 { Self.utf8("SN1", to: &p) }
        }
    }

    /// Java writes each `boolean` as a byte, which takes an `int32`.
    @Test func powerSaveState() throws {
        var state = PowerSaveState(isBatterySaverEnabled: true)
        state.locationMode = 3
        state.soundTriggerMode = 1
        state.brightnessFactor = 0.25
        try Self.check(state, from: .android11) { p, release in
            Self.ints(1, 0, 3, to: &p)
            if release >= .android12 { p.append(Int32(1)) }
            Self.floats(0.25, to: &p)
        }
    }

    @Test func cpuUsage() throws {
        try Self.check(CpuUsageInfo(active: 5, total: 9), from: .android11) { p, _ in Self.longs(5, 9, to: &p) }
    }

    @Test func bluetoothStats() throws {
        var first = BluetoothBatteryStats.UidStats(uid: 10_001)
        first.scanTimeMillis = 1
        first.unoptimizedScanTimeMillis = 2
        first.scanResultCount = 3
        first.rxTimeMillis = 4
        first.txTimeMillis = 5
        let stats = BluetoothBatteryStats(uidStats: [first, .init(uid: 10_002)])
        try Self.check(stats, from: .android13) { p, _ in
            Self.ints(2, 10_001, to: &p)
            Self.longs(1, 2, to: &p)
            p.append(Int32(3))
            Self.longs(4, 5, to: &p)
            p.append(Int32(10_002))
            Self.longs(0, 0, to: &p)
            p.append(Int32(0))
            Self.longs(0, 0, to: &p)
        }
    }

    /// Android 15 added the part in the background, and the aggregated locks.
    @Test func wakeLocks() throws {
        var lock = WakeLockStats.WakeLock(uid: 1000, name: "sync")
        lock.total = .init(timesAcquired: 1, totalTimeHeldMillis: 2, timeHeldMillis: 3)
        lock.background = .init(timesAcquired: 4, totalTimeHeldMillis: 5, timeHeldMillis: 6)
        var sum = lock
        sum.name = "all"
        sum.isAggregated = true
        func write(_ name: String, isAggregated: Bool, to p: inout Parcel, on release: AndroidRelease) {
            p.append(Int32(1000))
            p.append(name)
            if release >= .android15 { p.append(Int32(isAggregated ? 1 : 0)) }
            p.append(Int32(1))
            Self.longs(2, 3, to: &p)
            guard release >= .android15 else { return }
            p.append(Int32(4))
            Self.longs(5, 6, to: &p)
        }
        try Self.check(
            WakeLockStats(wakeLocks: [lock], aggregatedWakeLocks: [sum]), from: .android13
        ) { p, release in
            p.append(Int32(1))
            write("sync", isAggregated: false, to: &p, on: release)
            guard release >= .android15 else { return }
            p.append(Int32(1))
            write("all", isAggregated: true, to: &p, on: release)
        }
    }

    @Test func cellularStats() throws {
        var stats = CellularBatteryStats()
        stats.loggingDurationMillis = 1
        stats.kernelActiveTimeMillis = 2
        stats.sentPackets = 3
        stats.sentBytes = 4
        stats.receivedPackets = 5
        stats.receivedBytes = 6
        stats.sleepTimeMillis = 7
        stats.idleTimeMillis = 8
        stats.rxTimeMillis = 9
        stats.energyConsumedMaMillis = 10
        stats.timeInRatMillis = [11, 12]
        stats.timeInRxSignalStrengthLevelMillis = [13]
        stats.txTimeMillis = nil
        stats.monitoredRailChargeConsumedMaMillis = 14
        try Self.check(stats, from: .android11) { p, _ in
            Self.longs(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, to: &p)
            Self.array([11, 12] as [Int64], to: &p)
            Self.array([13] as [Int64], to: &p)
            p.append(Int32(-1))
            p.append(Int64(14))
        }
    }

    @Test func gpsStats() throws {
        var stats = GpsBatteryStats()
        stats.loggingDurationMillis = 1
        stats.energyConsumedMaMillis = 2
        try Self.check(stats, from: .android11) { p, _ in
            Self.longs(1, 2, to: &p)
            Self.array([0, 0] as [Int64], to: &p)
        }
    }

    @Test func wifiStats() throws {
        var stats = WifiBatteryStats()
        stats.loggingDurationMillis = 1
        stats.kernelActiveTimeMillis = 2
        stats.sentPackets = 3
        stats.sentBytes = 4
        stats.receivedPackets = 5
        stats.receivedBytes = 6
        stats.sleepTimeMillis = 7
        stats.scanTimeMillis = 8
        stats.idleTimeMillis = 9
        stats.rxTimeMillis = 10
        stats.txTimeMillis = 11
        stats.energyConsumedMaMillis = 12
        stats.appScanRequestCount = 13
        stats.timeInStateMillis = [14]
        stats.timeInRxSignalStrengthLevelMillis = [15, 16]
        stats.timeInSupplicantStateMillis = [17]
        stats.monitoredRailChargeConsumedMaMillis = 18
        try Self.check(stats, from: .android11) { p, _ in
            Self.longs(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, to: &p)
            Self.array([14] as [Int64], to: &p)
            Self.array([15, 16] as [Int64], to: &p)
            Self.array([17] as [Int64], to: &p)
            p.append(Int64(18))
        }
    }

    // MARK: - Vibrators

    @Test func externalVibration() throws {
        var vibration = ExternalVibration(
            uid: 10_001, packageName: "com.example", controller: Self.controller, token: Self.token)
        vibration.usage = 14
        vibration.contentType = 4
        vibration.flags = 0x800
        try Self.check(vibration, from: .android11) { p, _ in
            p.append(Int32(10_001))
            p.append("com.example")
            Self.ints(14, 4, -1, 0x800, to: &p)
            p.appendStrongBinder(Self.controller)
            p.appendStrongBinder(Self.token)
        }
    }

    @Test func vibratorInfo() throws {
        var info = VibratorInfo(id: 1, capabilities: 0x21)
        info.supportedEffects = [5: true, 0: false]
        info.supportedPrimitives = [7: 20, 1: 10]
        info.primitiveDelayMax = 2
        info.compositionSizeMax = 3
        info.pwlePrimitiveDurationMax = 4
        info.pwleSizeMax = 5
        info.qFactor = 6
        info.legacyFrequencyProfile.resonantFrequency = 150
        info.legacyFrequencyProfile.minFrequency = 100
        info.legacyFrequencyProfile.frequencyResolution = 0.5
        info.legacyFrequencyProfile.suggestedSafeRange = 50
        info.legacyFrequencyProfile.maxAmplitudes = [0.25, 1]
        info.frequencyProfile.resonantFrequency = 151
        info.frequencyProfile.frequencies = [100, 200]
        info.frequencyProfile.outputAccelerations = [0.5, 2]
        info.maxEnvelopeEffectSize = 16
        info.minEnvelopeEffectControlPointDurationMillis = 20
        info.maxEnvelopeEffectControlPointDurationMillis = 1000
        // Only Android 12 writes the safe range, so it is compared there alone.
        try Self.checkBytes(info, from: .android12) { p, release in
            p.append(Int32(1))
            p.append(Int64(0x21))
            Self.ints(2, 0, 0, 5, 1, to: &p)
            Self.ints(-1, to: &p)
            Self.ints(2, 1, 10, 7, 20, to: &p)
            Self.ints(2, 3, 4, 5, to: &p)
            Self.floats(6, to: &p)
            if release >= .android13 {
                Self.floats(150, 100, 0.5, to: &p)
            } else {
                p.append("android.os.VibratorInfo$FrequencyMapping")
                Self.floats(100, 150, 0.5, 50, to: &p)
            }
            Self.array([0.25, 1] as [Float], to: &p)
            guard release >= .android16 else { return }
            Self.floats(151, to: &p)
            Self.array([100, 200] as [Float], to: &p)
            Self.array([0.5, 2] as [Float], to: &p)
            Self.ints(16, 20, 1000, to: &p)
        }
    }

    /// ``check(_:from:sourceLocation:expected:)`` without the last comparison,
    /// for a value with fields that Android 16 does not write.
    private static func checkBytes<T: BinderParcelable>(
        _ value: T, from first: AndroidRelease, expected: (inout Parcel, AndroidRelease) throws -> Void
    ) throws {
        for release in AndroidRelease.allCases where release >= first {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expectedParcel = Parcel(), parcel = Parcel(), again = Parcel()
                try expected(&expectedParcel, release)
                try value.write(to: &parcel)
                #expect(parcel == expectedParcel, "\(T.self) on \(release)")
                var reader = expectedParcel.reader()
                let read = try T(from: &reader)
                #expect(reader.isAtEnd, "\(T.self) on \(release)")
                try read.write(to: &again)
                #expect(again == expectedParcel, "\(T.self) on \(release)")
            }
        }
    }

    // MARK: - Storage

    @Test(arguments: [nil, "primary_physical"]) func storageVolume(uuid: String?) throws {
        var volume = StorageVolume(
            id: "emulated;0", path: "/storage/emulated/0", internalPath: "/data/media/0", state: "mounted")
        volume.description = "Shared"
        volume.isPrimary = true
        volume.isEmulated = true
        volume.isExternallyManaged = true
        volume.maxFileSize = 99
        volume.owner = UserHandle(identifier: 10)
        volume.storageUuid = uuid
        try Self.check(volume, from: .android11) { p, release in
            Self.utf8("emulated;0", "/storage/emulated/0", "/data/media/0", "Shared", to: &p)
            Self.ints(1, 0, 1, to: &p)
            if release >= .android13 { p.append(Int32(1)) }
            p.append(Int32(0))
            p.append(Int64(99))
            p.append("android.os.UserHandle")
            p.append(Int32(10))
            if release >= .android12 {
                p.append(Int32(uuid == nil ? 0 : 1))
                if let uuid { Self.utf8(uuid, to: &p) }
            }
            Self.utf8(nil, "mounted", to: &p)
        }
    }

    /// Java writes the volume with `writeString8`, but the disk in it with
    /// `writeString`.
    @Test func volumeInfo() throws {
        var volume = VolumeInfo(
            id: "public:8,1", type: 0, disk: DiskInfo(id: "disk:8,0", flags: 8, size: 64), partGuid: "guid")
        volume.mountFlags = 2
        volume.mountUserId = 10
        volume.state = 3
        volume.fsType = "vfat"
        volume.fsUuid = "1234-ABCD"
        volume.fsLabel = "CARD"
        volume.path = "/storage/1234-ABCD"
        volume.internalPath = "/mnt/media_rw/1234-ABCD"
        try Self.check(volume, from: .android11) { p, _ in
            Self.utf8("public:8,1", to: &p)
            Self.ints(0, 1, to: &p)
            p.append("disk:8,0")
            p.append(Int32(8))
            p.append(Int64(64))
            Self.ints(-1, 0, -1, to: &p)
            Self.utf8("guid", to: &p)
            Self.ints(2, 10, 3, to: &p)
            Self.utf8("vfat", "1234-ABCD", "CARD", "/storage/1234-ABCD", "/mnt/media_rw/1234-ABCD", to: &p)
        }
        try Self.check(VolumeInfo(id: "private", type: 1, disk: nil, partGuid: nil), from: .android11) { p, _ in
            Self.utf8("private", to: &p)
            Self.ints(1, 0, -1, 0, -10_000, 0, -1, -1, -1, -1, -1, to: &p)
        }
    }

    @Test func volumeRecord() throws {
        var record = VolumeRecord(type: 0, fsUuid: "1234-ABCD")
        record.nickname = "Card"
        record.userFlags = 1
        record.createdMillis = 2
        record.lastSeenMillis = 3
        record.lastTrimMillis = 4
        record.lastBenchMillis = 5
        try Self.check(record, from: .android11) { p, _ in
            p.append(Int32(0))
            p.append("1234-ABCD")
            p.append(Int32(-1))
            p.append("Card")
            p.append(Int32(1))
            Self.longs(2, 3, 4, 5, to: &p)
        }
    }
}
