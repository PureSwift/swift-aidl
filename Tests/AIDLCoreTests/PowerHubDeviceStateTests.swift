import Binder
import Testing
@testable import AndroidFramework

/// `BatterySaverPolicyConfig`, `ContextHubInfo` and `DeviceStateInfo`
/// against their Java `writeToParcel` layouts.
@Suite struct PowerHubDeviceStateTests {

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

    @Test func batterySaverPolicyConfigReplacesDisableSoundTriggerInAndroid12() throws {
        var config = BatterySaverPolicyConfig(
            adjustBrightnessFactor: 0.5, deferFullBackup: true,
            deviceSpecificSettings: [.init(key: "cpufreq-i", value: "0:1800000")], disableAnimation: true,
            disableSoundTrigger: true, enableDataSaver: true, locationMode: 3
        )
        func head(_ parcel: inout Parcel) {
            parcel.appendFloat(0.5)
            for flag in [false, true, false] { parcel.append(flag) }
            parcel.append(Int32(1)); parcel.append("cpufreq-i"); parcel.append("0:1800000")
            for flag in [true, false, false, false] { parcel.append(flag) }
        }
        let tail = [false, false, true, false, false, false, false, false]
        try Self.check(config, on: .android11) {
            head(&$0); $0.append(true)
            for flag in tail { $0.append(flag) }
            $0.append(Int32(3))
        }
        config.disableSoundTrigger = false
        config.soundTriggerMode = 2
        try Self.check(config, on: .android12) {
            head(&$0)
            for flag in tail { $0.append(flag) }
            $0.append(Int32(3)); $0.append(Int32(2))
        }
    }

    @Test func contextHubInfoAddsReliableMessagesInAndroid15() throws {
        var info = ContextHubInfo(
            id: 0, name: "CHRE", vendor: "Google", toolchain: "clang", platformVersion: 1, toolchainVersion: 2,
            peakMips: 350, maxPacketLengthBytes: 4_000, chrePlatformId: 0x476F_6F67_6C00_0001,
            chreApiMajorVersion: 1, chreApiMinorVersion: 9, chrePatchVersion: 3, supportedSensors: [1, 4],
            memoryRegions: [MemoryRegion(sizeBytes: 65_536, sizeBytesFree: 1_024, isWritable: true)]
        )
        func body(_ parcel: inout Parcel) throws {
            parcel.append(Int32(0)); parcel.append("CHRE"); parcel.append("Google"); parcel.append("clang")
            parcel.append(Int32(1)); parcel.append(Int32(2))
            for value: Float in [350, 0, 0, 0] { parcel.appendFloat(value) }
            parcel.append(Int32(4_000)); parcel.append(Int64(0x476F_6F67_6C00_0001))
            for value: Int32 in [1, 9, 3, 2, 2, 1, 4] { parcel.append(value) }
            parcel.append(Int32(1)); parcel.append(Int32(1))
            for value: Int32 in [65_536, 1_024, 1, 1, 0] { parcel.append(value) }
        }
        try Self.check(info, on: .android14) { try body(&$0) }
        info.supportsReliableMessages = true
        try Self.check(info, on: .android15) { try body(&$0); $0.append(true) }
    }

    @Test func deviceStateInfoWritesConfigurationsFromAndroid15() throws {
        let closed = DeviceState(identifier: 0, name: "CLOSED", systemProperties: [1], physicalProperties: [11])
        let open = DeviceState(identifier: 2, name: "OPENED", systemProperties: [3, 1], physicalProperties: [13])
        let info = DeviceStateInfo(supportedStates: [closed, open], baseState: open, currentState: closed)
        try Self.check(info, on: .android15) {
            $0.append(Int32(2))
            for (state, system, physical): (DeviceState, [Int32], [Int32]) in [
                (closed, [1], [11]), (open, [1, 3], [13]), (open, [1, 3], [13]), (closed, [1], [11]),
            ] {
                $0.append(Int32(1)); $0.append(state.identifier); $0.appendString8(state.name)
                for properties in [system, physical] {
                    $0.append(Int32(properties.count))
                    for property in properties { try Bundle.Value.int(property).write(to: &$0) }
                }
            }
        }
        let identifiers = DeviceStateInfo(
            supportedStates: [DeviceState(identifier: 0), DeviceState(identifier: 2)],
            baseState: DeviceState(identifier: 2), currentState: DeviceState(identifier: 0)
        )
        try Self.check(identifiers, on: .android14) {
            for value: Int32 in [2, 0, 2, 2, 0] { $0.append(value) }
        }
    }
}
