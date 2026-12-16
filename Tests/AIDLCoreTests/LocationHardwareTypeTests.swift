@testable import AndroidFramework
import Binder
import Testing

/// `android.location.Location` and the `android.hardware.location` types,
/// against field lists taken from each release's Java `writeToParcel`.
@Suite struct LocationHardwareTypeTests {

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

    private static func doubles(_ values: Double..., to parcel: inout Parcel) {
        for value in values { parcel.append(Int64(bitPattern: value.bitPattern)) }
    }

    private static func strings(_ values: String?..., to parcel: inout Parcel) {
        for value in values { if let value { parcel.append(value) } else { parcel.appendNullString() } }
    }

    /// A `writeStringArray` or `writeStringList`.
    private static func list(_ values: [String], to parcel: inout Parcel) {
        parcel.append(Int32(values.count))
        for value in values { parcel.append(value) }
    }

    /// A `writeFloatArray` or `writeIntArray`.
    private static func array(_ values: [Float], to parcel: inout Parcel) {
        parcel.append(Int32(values.count))
        for value in values { floats(value, to: &parcel) }
    }

    private static func array(_ values: [Int32], to parcel: inout Parcel) {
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

    // MARK: - Location

    private static let extras = Bundle(["satellites": .int(7)])

    @Test func location() throws {
        var location = Location(provider: "gps", latitude: 1.5, longitude: -2.5)
        location.timeMillis = 3
        location.elapsedRealtimeNanos = 4
        location.elapsedRealtimeUncertaintyNanos = 5.5
        location.altitude = 6.5
        location.speed = 7.5
        location.bearing = 8.5
        location.horizontalAccuracyMeters = 9.5
        location.verticalAccuracyMeters = 10.5
        location.speedAccuracyMetersPerSecond = 11.5
        location.bearingAccuracyDegrees = 12.5
        location.mslAltitudeMeters = 13.5
        location.mslAltitudeAccuracyMeters = 14.5
        location.isMock = true
        location.extras = Self.extras
        try Self.check(location, from: .android11) { p, release in
            if release == .android11 {
                Self.strings("gps", to: &p)
                Self.longs(3, 4, to: &p)
                Self.doubles(5.5, to: &p)
                Self.ints(0x1ff, to: &p)
            } else {
                if release >= .android13 { Self.utf8("gps", to: &p) } else { Self.strings("gps", to: &p) }
                Self.ints(release >= .android14 ? 0x7ff : 0x1ff, to: &p)
                Self.longs(3, 4, to: &p)
                Self.doubles(5.5, to: &p)
            }
            Self.doubles(1.5, -2.5, 6.5, to: &p)
            Self.floats(7.5, 8.5, 9.5, 10.5, 11.5, 12.5, to: &p)
            if release >= .android14 {
                Self.doubles(13.5, to: &p)
                Self.floats(14.5, to: &p)
            }
            try p.appendBundle(Self.extras)
        }
    }

    /// What is not known is `0` on Android 11, and left out later.
    @Test func sparseLocation() throws {
        var location = Location(provider: nil, latitude: 1.5, longitude: -2.5)
        location.bearing = 8.5
        location.verticalAccuracyMeters = 10.5
        try Self.check(location, from: .android11) { p, release in
            if release == .android11 {
                Self.strings(nil, to: &p)
                Self.longs(0, 0, to: &p)
                Self.doubles(0, to: &p)
                Self.ints(0x24, to: &p)
                Self.doubles(1.5, -2.5, 0, to: &p)
                Self.floats(0, 8.5, 0, 10.5, 0, 0, to: &p)
            } else {
                if release >= .android13 { Self.utf8(nil, to: &p) } else { Self.strings(nil, to: &p) }
                Self.ints(0x24, to: &p)
                Self.longs(0, 0, to: &p)
                Self.doubles(1.5, -2.5, to: &p)
                Self.floats(8.5, 10.5, to: &p)
            }
            try p.appendBundle(nil)
        }
    }

    /// Each optional field alone, so that no two share a bit.
    @Test func locationFieldBits() throws {
        let cases: [(Int32, (inout Location) -> Void)] = [
            (1 << 0, { $0.altitude = 1 }), (1 << 1, { $0.speed = 1 }), (1 << 2, { $0.bearing = 1 }),
            (1 << 3, { $0.horizontalAccuracyMeters = 1 }), (1 << 4, { $0.isMock = true }),
            (1 << 5, { $0.verticalAccuracyMeters = 1 }), (1 << 6, { $0.speedAccuracyMetersPerSecond = 1 }),
            (1 << 7, { $0.bearingAccuracyDegrees = 1 }), (1 << 8, { $0.elapsedRealtimeUncertaintyNanos = 1 }),
            (1 << 9, { $0.mslAltitudeMeters = 1 }), (1 << 10, { $0.mslAltitudeAccuracyMeters = 1 }),
        ]
        for (bit, set) in cases {
            var location = Location(provider: "gps", latitude: 0, longitude: 0)
            set(&location)
            try AndroidRelease.$scoped.withValue(.android16) { () throws in
                var parcel = Parcel()
                try location.write(to: &parcel)
                var reader = parcel.reader()
                _ = try reader.readString8()
                #expect(try reader.readInt32() == bit)
                var whole = parcel.reader()
                #expect(try Location(from: &whole) == location)
            }
        }
    }

    @Test func geofenceMonitorEvent() throws {
        let location = Location(provider: "gps", latitude: 1, longitude: 2)
        let event = GeofenceHardwareMonitorEvent(
            monitoringType: 1, monitoringStatus: 2, sourceTechnologies: 3, location: location)
        try Self.check(event, from: .android11) { p, _ in
            Self.ints(1, 2, 3, to: &p)
            Self.strings("android.location.Location", to: &p)
            try location.write(to: &p)
        }
        try Self.check(
            GeofenceHardwareMonitorEvent(monitoringType: 1, monitoringStatus: 2, sourceTechnologies: 3),
            from: .android11
        ) { p, _ in
            Self.ints(1, 2, 3, to: &p)
            Self.strings(nil, to: &p)
        }
    }

    @Test func activityChangedEvent() throws {
        let event = ActivityChangedEvent(events: [
            ActivityRecognitionEvent(activity: "walking", eventType: 1, timestampNanos: 2),
            ActivityRecognitionEvent(activity: "still", eventType: 3, timestampNanos: 4),
        ])
        try Self.check(event, from: .android11) { p, _ in
            Self.ints(2, 2, 1, to: &p)
            Self.strings("walking", to: &p)
            Self.ints(1, to: &p)
            Self.longs(2, to: &p)
            Self.ints(1, to: &p)
            Self.strings("still", to: &p)
            Self.ints(3, to: &p)
            Self.longs(4, to: &p)
        }
    }

    // MARK: - Context hubs

    @Test func nanoApp() throws {
        var app = NanoApp(publisher: "Example", name: "app", appId: 1, appVersion: 2, appBinary: [1, 2, 3, 4, 5])
        app.neededReadMemoryBytes = 3
        app.neededWriteMemoryBytes = 4
        app.neededExecutableMemoryBytes = 5
        app.neededSensors = [6, 7]
        app.outputEvents = [8]
        try Self.check(app, from: .android11) { p, _ in
            Self.strings("Example", "app", to: &p)
            Self.longs(1, to: &p)
            Self.ints(2, 3, 4, 5, 2, to: &p)
            Self.array([Int32(6), 7], to: &p)
            Self.ints(1, to: &p)
            Self.array([Int32(8)], to: &p)
            Self.ints(5, 5, 0x0403_0201, 5, to: &p)
        }
    }

    @Test func nanoAppBinary() throws {
        try Self.check(NanoAppBinary(bytes: [1, 2, 3, 4, 5]), from: .android11) { p, _ in
            Self.ints(5, 5, 0x0403_0201, 5, to: &p)
        }
    }

    @Test func mismatchedCountIsRejected() {
        var parcel = Parcel()
        Self.ints(4, 5, 0x0403_0201, 5, to: &parcel)
        var reader = parcel.reader()
        #expect(throws: ParcelError.invalidLength(4)) { try NanoAppBinary(from: &reader) }
    }

    @Test func nanoAppFilter() throws {
        let filter = NanoAppFilter(appId: 1, appVersion: 2, versionRestrictionMask: 8, vendorMask: 4)
        try Self.check(filter, from: .android11) { p, _ in
            Self.longs(1, to: &p)
            Self.ints(2, 8, to: &p)
            Self.longs(4, to: &p)
        }
    }

    @Test func nanoAppInstanceInfo() throws {
        var info = NanoAppInstanceInfo(handle: 1, appId: 2, appVersion: 3)
        info.publisher = "Example"
        info.name = "app"
        info.contextHubId = 4
        info.neededReadMemoryBytes = 5
        info.neededWriteMemoryBytes = 6
        info.neededExecutableMemoryBytes = 7
        info.neededSensors = [8]
        info.outputEvents = [9, 10]
        try Self.check(info, from: .android11) { p, _ in
            Self.strings("Example", "app", to: &p)
            Self.ints(1, to: &p)
            Self.longs(2, to: &p)
            Self.ints(3, 4, 5, 6, 7, 1, to: &p)
            Self.array([Int32(8)], to: &p)
            Self.ints(2, to: &p)
            Self.array([Int32(9), 10], to: &p)
        }
    }

    @Test func nanoAppState() throws {
        let state = NanoAppState(
            nanoAppId: 1, nanoAppVersion: 2, isEnabled: true, permissions: ["a", "b"],
            rpcServices: [NanoAppRpcService(id: 3, version: 4)])
        try Self.check(state, from: .android11) { p, release in
            Self.longs(1, to: &p)
            Self.ints(2, 1, to: &p)
            if release >= .android12 { Self.list(["a", "b"], to: &p) }
            if release >= .android13 {
                Self.ints(1, to: &p)
                Self.strings("android.hardware.location.NanoAppRpcService", to: &p)
                Self.longs(3, to: &p)
                Self.ints(4, to: &p)
            }
        }
    }

    @Test func contextHub() throws {
        let hub = ContextHubInfo(id: 1, name: "hub", vendor: "vendor", toolchain: nil, supportedSensors: [2])
        try Self.check(HubInfo(id: 3, hub: .contextHub(hub)), from: .android16) { p, _ in
            Self.longs(3, to: &p)
            Self.ints(0, to: &p)
            try hub.write(to: &p)
        }
    }

    @Test func vendorHub() throws {
        var vendor = VendorHubInfo(name: "hub", version: 1, extendedInfo: [1, 0, 0, 0, 2, 0, 0, 0])
        vendor.extendedInfoStability = 1
        try Self.check(HubInfo(id: 3, hub: .vendorHub(vendor)), from: .android16) { p, _ in
            Self.longs(3, to: &p)
            Self.ints(1, to: &p)
            Self.strings("hub", to: &p)
            Self.ints(1, 1, 8, 1, 2, to: &p)
        }
        try Self.check(
            HubInfo(id: 3, hub: .vendorHub(VendorHubInfo(name: "hub", version: 1))), from: .android16
        ) { p, _ in
            Self.longs(3, to: &p)
            Self.ints(1, to: &p)
            Self.strings("hub", to: &p)
            Self.ints(1, 0, 0, to: &p)
        }
    }

    @Test func unknownHubIsRejected() {
        var parcel = Parcel()
        Self.longs(3, to: &parcel)
        Self.ints(2, to: &parcel)
        var reader = parcel.reader()
        #expect(throws: ParcelError.invalidLength(2)) { try HubInfo(from: &reader) }
    }
}
