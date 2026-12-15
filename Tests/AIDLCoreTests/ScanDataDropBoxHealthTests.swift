import Binder
import SystemPackage
import Testing
@testable import AndroidFramework

/// Scan data, drop box, health and install constraint parcelables against
/// their Java `writeToParcel` layouts.
@Suite struct ScanDataDropBoxHealthTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on releases: [AndroidRelease] = [.android11, .android16],
        expected: (inout Parcel) throws -> Void
    ) throws {
        for release in releases {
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
    }

    private static func ints(_ values: [Int32], to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static let results = [WifiScanResult(bssid: "02:00:00:00:00:01"), WifiScanResult(bssid: "02:00:00:00:00:02")]

    @Test func scanDataBeforeAndroid16() throws {
        let data = WifiScanner.ScanData(id: 1, flags: 2, bucketsScanned: 3, scannedBands: 4, results: Self.results)
        try Self.check(data, on: [.android11, .android15]) {
            Self.ints([1, 2, 3, 4, 2], to: &$0)
            for result in Self.results { $0.append("android.net.wifi.ScanResult"); try result.write(to: &$0) }
        }
    }

    @Test func scanDataFromAndroid16() throws {
        let data = WifiScanner.ScanData(id: 1, flags: 2, bucketsScanned: 3, scannedBands: 4, results: Self.results)
        try Self.check(data, on: [.android16]) {
            Self.ints([1, 2, 3, 4, 2], to: &$0)
            $0.append("android.net.wifi.ScanResult")
            for result in Self.results { $0.append(Int32(1)); try result.write(to: &$0) }
        }
        try Self.check(WifiScanner.ScanData(id: 1)) { Self.ints([1, 0, 0, 0, 0], to: &$0) }
    }

    @Test func scanDataFetchesResultsThatDidNotFit() async throws {
        let results = (0 ..< 200).map { index in
            var result = WifiScanResult(bssid: "\(index)")
            result.capabilities = String(repeating: "c", count: 1000)
            return result
        }
        try await AndroidRelease.$scoped.withValue(.android16) {
            var parcel = Parcel()
            try WifiScanner.ScanData(id: 1, results: results).write(to: &parcel)
            var reader = parcel.reader()
            let read = try WifiScanner.ScanData(from: &reader)
            #expect(reader.isAtEnd && read.hasMoreResults)
            #expect(!read.results.isEmpty && read.results == Array(results.prefix(read.results.count)))
            #expect(try await read.allResults() == results)
        }
    }

    @Test func dropBoxEntries() throws {
        let file = ParcelFileDescriptor(.standardOutput)
        func check(_ contents: DropBoxManager.Entry.Contents?, flags: Int32, tail: (inout Parcel) throws -> Void) throws {
            let entry = DropBoxManager.Entry(
                tag: "crash", timeMillis: 5, contents: contents, isText: contents != nil, isGzipped: contents == .file(file)
            )
            try Self.check(entry) { $0.append("crash"); $0.append(Int64(5)); $0.append(flags); try tail(&$0) }
        }
        try check(nil, flags: 1 | 8) { $0.append(Int32(-1)) }
        try check(.data([1, 2]), flags: 2 | 8) { $0.append(bytes: [1, 2]) }
        try check(.file(file), flags: 2 | 4) { try file.write(to: &$0) }
    }

    @Test func installConstraints() throws {
        try Self.check(PackageInstaller.InstallConstraints([.deviceIdle, .notInCall]), on: [.android14, .android16]) {
            $0.append(Int32(0x11))
        }
        #expect(PackageInstaller.InstallConstraints.gentleUpdate.rawValue == 4)
    }

    @Test func healthStats() throws {
        let process = HealthStats(dataType: "ProcessHealthStats", measurement: [30_001: 9])
        let user = HealthStats(
            dataType: "UidHealthStats", timer: [10_002: TimerStat(count: 1, time: 2), 10_001: TimerStat(count: 3, time: 4)],
            measurement: [10_003: 5], stats: [10_014: ["process": process]],
            timers: [10_005: ["lock": TimerStat(count: 6, time: 7)]], measurements: [10_006: ["b": 8, "a": 7]]
        )
        try Self.check(HealthStatsParceler(user)) {
            $0.append("UidHealthStats")
            Self.ints([2, 10_001, 3], to: &$0); $0.append(Int64(4))  // ascending keys
            Self.ints([10_002, 1], to: &$0); $0.append(Int64(2))
            Self.ints([1, 10_003], to: &$0); $0.append(Int64(5))
            Self.ints([1, 10_014, 1], to: &$0); $0.append("process")
            $0.append("ProcessHealthStats"); Self.ints([0, 1, 30_001], to: &$0); $0.append(Int64(9))
            Self.ints([0, 0, 0], to: &$0)
            Self.ints([1, 10_005, 1], to: &$0); $0.append("lock"); $0.append(Int32(6)); $0.append(Int64(7))
            Self.ints([1, 10_006, 2], to: &$0); $0.append("a"); $0.append(Int64(7)); $0.append("b"); $0.append(Int64(8))
        }
    }
}
