@testable import AndroidFramework
import Binder
import Testing

/// The `android.bluetooth` types of audio codecs, pairing, distance
/// measurement and connection quality, against field lists taken from each
/// release's Java `writeToParcel`.
@Suite struct BluetoothServiceTypeTests {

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

    private static func doubles(_ values: Double..., to parcel: inout Parcel) {
        for value in values { parcel.append(Int64(bitPattern: value.bitPattern)) }
    }

    private static let address = "00:11:22:AA:BB:CC"

    /// Android 14 added the address type.
    @Test func device() throws {
        try Self.check(BluetoothDevice(address: Self.address, addressType: .random), from: .android11) { p, release in
            p.append(Self.address)
            if release >= .android14 { p.append(Int32(1)) }
        }
    }

    @Test func audioConfig() throws {
        try Self.check(
            BluetoothAudioConfig(sampleRate: 44_100, channelConfig: 12, audioFormat: 2), from: .android11
        ) { p, _ in Self.ints(44_100, 12, 2, to: &p) }
    }

    private static func codec(_ type: Int32) -> BluetoothCodecConfig {
        var config = BluetoothCodecConfig(
            codecType: type, codecPriority: 1_000_000, sampleRate: 3, bitsPerSample: 4, channelMode: 2)
        config.codecSpecific1 = 5
        config.codecSpecific2 = 6
        config.codecSpecific3 = 7
        config.codecSpecific4 = -8
        return config
    }

    private static func write(codec type: Int32, to p: inout Parcel) {
        ints(type, 1_000_000, 3, 4, 2, to: &p)
        longs(5, 6, 7, -8, to: &p)
    }

    @Test func codecConfig() throws {
        try Self.check(Self.codec(4), from: .android11) { p, _ in Self.write(codec: 4, to: &p) }
    }

    @Test func codecStatus() throws {
        let status = BluetoothCodecStatus(
            codecConfig: Self.codec(4), codecsLocalCapabilities: [Self.codec(0), Self.codec(1)],
            codecsSelectableCapabilities: [])
        try Self.check(status, from: .android11) { p, _ in
            p.append(Int32(1))
            Self.write(codec: 4, to: &p)
            p.append(Int32(2))
            for type: Int32 in [0, 1] {
                p.append(Int32(1))
                Self.write(codec: type, to: &p)
            }
            p.append(Int32(0))
        }
        let empty = BluetoothCodecStatus(
            codecConfig: nil, codecsLocalCapabilities: nil, codecsSelectableCapabilities: nil)
        try Self.check(empty, from: .android11) { p, _ in Self.ints(0, -1, -1, to: &p) }
    }

    @Test func codecType() throws {
        try Self.check(
            BluetoothCodecType(nativeCodecType: 4, codecId: 0xAA01_2DFF, codecName: "LDAC"), from: .android15
        ) { p, _ in
            p.append(Int32(4))
            p.append(Int64(0xAA01_2DFF))
            p.append("LDAC")
        }
    }

    @Test func hearingAid() throws {
        try Self.check(
            BluetoothHearingAid.AdvertisementServiceData(capability: 7, truncatedHiSyncId: 0x1234), from: .android14
        ) { p, _ in Self.ints(7, 0x1234, to: &p) }
    }

    @Test func hidQualityOfService() throws {
        let settings = BluetoothHidDeviceAppQosSettings(
            serviceType: 1, tokenRate: 800, tokenBucketSize: 9, peakBandwidth: 0, latencyMicros: 11_250,
            delayVariationMicros: -1)
        try Self.check(settings, from: .android11) { p, _ in Self.ints(1, 800, 9, 0, 11_250, -1, to: &p) }
    }

    /// Java's byte is signed, and written as an `int32`.
    @Test func hidSettings() throws {
        var settings = BluetoothHidDeviceAppSdpSettings(name: "Pad", subclass: 0xC0, descriptors: [5, 1, 9])
        settings.provider = "Me"
        try Self.check(settings, from: .android11) { p, _ in
            p.append("Pad")
            p.append(Int32(-1))
            p.append("Me")
            p.append(Int32(-64))
            p.append(bytes: [5, 1, 9])
        }
    }

    @Test func bufferConstraints() throws {
        let constraints = BufferConstraints(constraints: [
            BufferConstraint(defaultMillis: 100, maxMillis: 200, minMillis: 50),
            BufferConstraint(defaultMillis: 1, maxMillis: 2, minMillis: 0),
        ])
        try Self.check(constraints, from: .android12) { p, release in
            p.append(Int32(2))
            for values: [Int32] in [[100, 200, 50], [1, 2, 0]] {
                if release >= .android16 {
                    p.append(Int32(1))
                } else {
                    p.append(Int32(4))
                    // The length of the rest: 76 bytes of class name, 12 of fields.
                    if release >= .android13 { p.append(Int32(88)) }
                    p.append("android.bluetooth.BufferConstraint")
                }
                for item in values { p.append(item) }
            }
        }
    }

    @Test func outOfBandData() throws {
        let address: [UInt8] = [1, 2, 3, 4, 5, 6, 0]
        let hash = [UInt8](repeating: 7, count: 16), random = [UInt8](repeating: 8, count: 16)
        let key = [UInt8](repeating: 9, count: 16)
        var data = OobData(deviceAddressWithType: address, confirmationHash: hash)
        data.randomizerHash = random
        data.deviceName = [0x41]
        data.classicLength = [10, 0]
        data.classOfDevice = [1, 2, 3]
        data.leDeviceRole = 2
        data.leTemporaryKey = key
        data.leAppearance = nil
        data.leFlags = 1
        try Self.check(data, from: .android11) { p, release in
            guard release >= .android12 else {
                for bytes in [address, key, hash, random] { p.append(bytes: bytes) }
                return
            }
            for bytes in [address, hash, random, [0x41], [10, 0], [1, 2, 3]] { p.append(bytes: bytes) }
            p.append(Int32(2))
            p.append(bytes: key)
            p.append(Int32(-1))
            p.append(Int32(1))
        }
    }

    @Test func periodicAdvertisingReport() throws {
        let report = PeriodicAdvertisingReport(syncHandle: 3, txPower: -7, rssi: -60, dataStatus: 2, data: [2, 1, 6])
        try Self.check(report, from: .android11) { p, _ in
            Self.ints(3, -7, -60, 2, 1, to: &p)
            p.append(bytes: [2, 1, 6])
        }
        let empty = PeriodicAdvertisingReport(syncHandle: 3, txPower: 127, rssi: -60, data: nil)
        try Self.check(empty, from: .android11) { p, _ in Self.ints(3, 127, -60, 0, 0, to: &p) }
    }

    @Test func distanceMeasurementMethod() throws {
        try Self.check(
            DistanceMeasurementMethod(id: 2, isAzimuthAngleSupported: true, isAltitudeAngleSupported: false),
            from: .android14
        ) { p, _ in Self.ints(2, 1, 0, to: &p) }
    }

    @Test(arguments: [true, false]) func distanceMeasurementParams(hasSounding: Bool) throws {
        var params = DistanceMeasurementParams(
            device: BluetoothDevice(address: Self.address, addressType: .random), durationSeconds: 60,
            frequency: 2, methodId: 2)
        if hasSounding {
            params.channelSoundingParams = ChannelSoundingParams(sightType: 1, locationType: 2, csSecurityLevel: 4)
        }
        try Self.check(params, from: .android14) { p, release in
            if release < .android16 { p.append("android.bluetooth.BluetoothDevice") }
            p.append(Self.address)
            Self.ints(1, 60, 2, 2, to: &p)
            guard release >= .android15 else { return }
            if release >= .android16 {
                p.append(Int32(hasSounding ? 1 : 0))
            } else {
                p.appendOptionalString(hasSounding ? "android.bluetooth.le.ChannelSoundingParams" : nil)
            }
            if hasSounding { Self.ints(1, 2, 4, to: &p) }
        }
    }

    @Test func distanceMeasurementResult() throws {
        var result = DistanceMeasurementResult(meters: 1.5, errorMeters: 0.25)
        result.azimuthAngle = 10
        result.errorAzimuthAngle = 11
        result.altitudeAngle = -12
        result.errorAltitudeAngle = 13
        result.delaySpreadMeters = 14
        result.confidenceLevel = 0.5
        result.detectedAttackLevel = 3
        result.velocityMetersPerSecond = -2
        result.measurementTimestampNanos = 99
        try Self.check(result, from: .android14) { p, release in
            Self.doubles(1.5, 0.25, 10, 11, -12, 13, to: &p)
            if release >= .android15 {
                Self.doubles(14, 0.5, to: &p)
                p.append(Int32(3))
                Self.doubles(-2, to: &p)
            }
            if release >= .android16 { p.append(Int64(99)) }
        }
    }

    // MARK: - Quality reports

    private static func report(
        _ id: Int32, _ details: BluetoothQualityReport.Details? = nil
    ) -> BluetoothQualityReport {
        var common = BluetoothQualityReport.BqrCommon(qualityReportId: id)
        common.packetType = 1
        common.connectionHandle = 2
        common.connectionRole = 3
        common.txPowerLevel = 4
        common.rssi = -5
        common.snr = 6
        common.unusedAfhChannelCount = 7
        common.afhSelectUnidealChannelCount = 8
        common.lsto = 9
        common.piconetClock = 10
        common.retransmissionCount = 11
        common.noRxCount = 12
        common.nakCount = 13
        common.lastTxAckTimestamp = 14
        common.flowOffCount = 15
        common.lastFlowOnTimestamp = 16
        common.overflowCount = 17
        common.underflowCount = 18
        common.address = "peer"
        common.calFailedItemCount = 19
        common.txTotalPackets = 20
        common.txUnacknowledgedPackets = 21
        common.txFlushPackets = 22
        common.txLastSubeventPackets = 23
        common.crcErrorPackets = 24
        common.rxDupPackets = 25
        common.rxUnreceivedPackets = 26
        common.coexInfoMask = 27
        var report = BluetoothQualityReport(common: common, details: details)
        report.address = address
        report.lmpVersion = 30
        report.lmpSubversion = 31
        report.manufacturerId = 32
        report.name = "Buds"
        report.bluetoothClass = 0x240404
        return report
    }

    private static func write(report id: Int32, to p: inout Parcel, on release: AndroidRelease) {
        p.append(address)
        ints(30, 31, 32, to: &p)
        p.append("Buds")
        p.append(Int32(0x240404))
        ints(id, 1, 2, 3, 4, -5, 6, 7, 8, 9, to: &p)
        longs(10, 11, 12, 13, 14, 15, 16, 17, 18, to: &p)
        p.append("peer")
        p.append(Int32(19))
        if release >= .android16 {
            longs(20, 21, 22, 23, 24, 25, 26, to: &p)
            p.append(Int32(27))
        }
    }

    @Test func qualityReportWithoutDetails() throws {
        try Self.check(Self.report(1), from: .android14) { Self.write(report: 1, to: &$0, on: $1) }
    }

    @Test func linkTimeoutReport() throws {
        var lsto = BluetoothQualityReport.BqrVsLsto()
        lsto.connState = 1
        lsto.basebandStats = 2
        lsto.slotsUsed = 3
        lsto.cxmDenials = 4
        lsto.txSkipped = 5
        lsto.rfLoss = 6
        lsto.nativeClock = 7
        lsto.lastTxAckTimestamp = 8
        try Self.check(Self.report(2, .approachLsto(lsto)), from: .android14) { p, release in
            Self.write(report: 2, to: &p, on: release)
            p.append(Int32(1))
            Self.longs(2, 3, to: &p)
            Self.ints(4, 5, 6, to: &p)
            Self.longs(7, 8, to: &p)
        }
    }

    @Test func choppyAudioReports() throws {
        var music = BluetoothQualityReport.BqrVsA2dpChoppy()
        music.arrivalTime = 1
        music.scheduleTime = 2
        music.glitchCount = 3
        music.txCxmDenials = 4
        music.rxCxmDenials = 5
        music.aclTxQueueLength = 6
        music.linkQuality = 7
        try Self.check(Self.report(3, .a2dpChoppy(music)), from: .android14) { p, release in
            Self.write(report: 3, to: &p, on: release)
            Self.longs(1, 2, to: &p)
            Self.ints(3, 4, 5, 6, 7, to: &p)
        }
        var call = BluetoothQualityReport.BqrVsScoChoppy()
        call.glitchCount = 1
        call.intervalEsco = 2
        call.windowEsco = 3
        call.airFormat = 4
        call.instanceCount = 5
        call.txCxmDenials = 6
        call.rxCxmDenials = 7
        call.txAbortCount = 8
        call.lateDispatch = 9
        call.micIntrMiss = 10
        call.lpaIntrMiss = 11
        call.sprIntrMiss = 12
        call.plcFillCount = 13
        call.plcDiscardCount = 14
        call.missedInstanceCount = 15
        call.txRetransmitSlotCount = 16
        call.rxRetransmitSlotCount = 17
        call.goodRxFrameCount = 18
        try Self.check(Self.report(4, .scoChoppy(call)), from: .android14) { p, release in
            Self.write(report: 4, to: &p, on: release)
            for value in Int32(1)...18 { p.append(value) }
        }
    }

    @Test func failedConnectionReport() throws {
        let failure = BluetoothQualityReport.BqrConnectFail(failReason: 0x3A)
        try Self.check(Self.report(8, .connectFail(failure)), from: .android14) { p, release in
            Self.write(report: 8, to: &p, on: release)
            p.append(Int32(0x3A))
        }
    }

    /// Android 14 and 15 know neither, so write only what every report has.
    @Test func energyAndRadioReports() throws {
        var energy = BluetoothQualityReport.BqrEnergyMonitor()
        energy.avgCurrentConsume = 1
        energy.idleTotalTime = 2
        energy.idleStateEnterCount = 3
        energy.activeTotalTime = 4
        energy.activeStateEnterCount = 5
        energy.bredrTxTotalTime = 6
        energy.bredrTxStateEnterCount = 7
        energy.bredrTxAvgPowerLevel = 8
        energy.bredrRxTotalTime = 9
        energy.bredrRxStateEnterCount = 10
        energy.leTxTotalTime = 11
        energy.leTxStateEnterCount = 12
        energy.leTxAvgPowerLevel = 13
        energy.leRxTotalTime = 14
        energy.leRxStateEnterCount = 15
        energy.reportTotalTime = 16
        energy.rxActiveOneChainTime = 17
        energy.rxActiveTwoChainTime = 18
        energy.txiPaActiveOneChainTime = 19
        energy.txiPaActiveTwoChainTime = 20
        energy.txePaActiveOneChainTime = 21
        energy.txePaActiveTwoChainTime = 22
        try Self.check(Self.report(6, .energyMonitor(energy)), from: .android14) { p, release in
            Self.write(report: 6, to: &p, on: release)
            guard release >= .android16 else { return }
            for value in 1...22 {
                if [1, 8, 13].contains(value) { p.append(Int32(value)) } else { p.append(Int64(value)) }
            }
        }
        var radio = BluetoothQualityReport.BqrRfStats()
        radio.extensionInfo = 1
        radio.reportTimePeriod = 2
        radio.txPowerIPaBf = 3
        radio.txPowerEPaBf = 4
        radio.txPowerIPaDiv = 5
        radio.txPowerEPaDiv = 6
        radio.rssiChainOver50 = 7
        radio.rssiChain50To55 = 8
        radio.rssiChain55To60 = 9
        radio.rssiChain60To65 = 10
        radio.rssiChain65To70 = 11
        radio.rssiChain70To75 = 12
        radio.rssiChain75To80 = 13
        radio.rssiChain80To85 = 14
        radio.rssiChain85To90 = 15
        radio.rssiChainUnder90 = 16
        radio.rssiDeltaUnder2 = 17
        radio.rssiDelta2To5 = 18
        radio.rssiDelta5To8 = 19
        radio.rssiDelta8To11 = 20
        radio.rssiDeltaOver11 = 21
        try Self.check(Self.report(9, .rfStats(radio)), from: .android14) { p, release in
            Self.write(report: 9, to: &p, on: release)
            guard release >= .android16 else { return }
            p.append(Int32(1))
            for value in Int64(2)...21 { p.append(value) }
        }
    }

    @Test func mismatchedDetailsAreNotWritten() {
        let failure = BluetoothQualityReport.Details.connectFail(.init(failReason: 4))
        for report in [Self.report(2), Self.report(2, failure)] {
            var parcel = Parcel()
            #expect(throws: BluetoothQualityReportError.mismatchedDetails(qualityReportId: 2)) {
                try report.write(to: &parcel)
            }
        }
    }
}
