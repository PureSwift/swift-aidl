@testable import AndroidFramework
import Binder
import Testing

/// The `android.app.time` types and those of the time detectors, against field
/// lists taken from each release's Java `writeToParcel`.
@Suite struct TimeTypeTests {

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

    private static func strings(_ values: String?..., to parcel: inout Parcel) {
        for value in values { if let value { parcel.append(value) } else { parcel.appendNullString() } }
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

    private static let time = UnixEpochTime(elapsedRealtimeMillis: 1_000, unixEpochTimeMillis: 1_700_000_000_000)

    /// `writeParcelable` of the time, which was a `TimestampedValue<Long>`
    /// before Android 14.
    private static func time(to parcel: inout Parcel, _ release: AndroidRelease) {
        if release >= .android14 {
            strings("android.app.time.UnixEpochTime", to: &parcel)
            longs(1_000, to: &parcel)
        } else {
            strings("android.os.TimestampedValue", to: &parcel)
            longs(1_000, to: &parcel)
            ints(6, to: &parcel)
        }
        longs(1_700_000_000_000, to: &parcel)
    }

    /// `writeList` of one string.
    private static func info(_ string: String, to parcel: inout Parcel) {
        ints(1, 0, to: &parcel)
        strings(string, to: &parcel)
    }

    // MARK: - Suggestions

    @Test func externalTimeSuggestion() throws {
        let suggestion = ExternalTimeSuggestion(unixEpochTime: Self.time, debugInfo: ["car"])
        try Self.check(suggestion, from: .android12) { p, release in
            Self.time(to: &p, release)
            Self.info("car", to: &p)
        }
    }

    @Test func telephonyTimeSuggestion() throws {
        let suggestion = TelephonyTimeSuggestion(slotIndex: 1, unixEpochTime: Self.time, debugInfo: ["NITZ"])
        try Self.check(suggestion, from: .android11) { p, release in
            Self.ints(1, to: &p)
            Self.time(to: &p, release)
            Self.info("NITZ", to: &p)
        }
        try Self.check(TelephonyTimeSuggestion(slotIndex: 1, unixEpochTime: nil), from: .android11) { p, _ in
            Self.ints(1, to: &p)
            Self.strings(nil, to: &p)
            Self.ints(-1, to: &p)
        }
    }

    @Test func telephonyTimeZoneSuggestion() throws {
        let suggestion = TelephonyTimeZoneSuggestion(
            slotIndex: 1, zoneId: "Europe/London", matchType: 3, quality: 2, debugInfo: ["NITZ"])
        try Self.check(suggestion, from: .android11) { p, _ in
            Self.ints(1, to: &p)
            Self.strings("Europe/London", to: &p)
            Self.ints(3, 2, to: &p)
            Self.info("NITZ", to: &p)
        }
        try Self.check(TelephonyTimeZoneSuggestion(slotIndex: 1, zoneId: nil), from: .android11) { p, _ in
            Self.ints(1, to: &p)
            Self.strings(nil, to: &p)
            Self.ints(0, 0, -1, to: &p)
        }
    }

    // MARK: - States

    @Test func states() throws {
        try Self.check(TimeState(unixEpochTime: Self.time, userShouldConfirmTime: true), from: .android14) { p, release in
            Self.time(to: &p, release)
            Self.ints(1, to: &p)
        }
        try Self.check(TimeZoneState(id: "Europe/London", userShouldConfirmId: true), from: .android14) { p, _ in
            Self.utf8("Europe/London", to: &p)
            Self.ints(1, to: &p)
        }
    }

    private static let detectorStatus = TimeZoneDetectorStatus(
        detectorStatus: 3, telephonyTimeZoneAlgorithmStatus: TelephonyTimeZoneAlgorithmStatus(algorithmStatus: 2),
        locationTimeZoneAlgorithmStatus: LocationTimeZoneAlgorithmStatus(
            status: 3, primaryProviderStatus: 4,
            primaryProviderReportedStatus: TimeZoneProviderStatus(
                locationDetectionDependencyStatus: 5, connectivityDependencyStatus: 6,
                timeZoneResolutionOperationStatus: 1),
            secondaryProviderStatus: 2))

    private static func detectorStatus(to p: inout Parcel) {
        ints(3, to: &p)
        strings("android.app.time.TelephonyTimeZoneAlgorithmStatus", to: &p)
        ints(2, to: &p)
        strings("android.app.time.LocationTimeZoneAlgorithmStatus", to: &p)
        ints(3, 4, to: &p)
        strings("android.service.timezone.TimeZoneProviderStatus", to: &p)
        ints(5, 6, 1, 2, to: &p)
        strings(nil, to: &p)
    }

    @Test func timeZoneDetectorStatus() throws {
        try Self.check(Self.detectorStatus, from: .android14) { p, _ in Self.detectorStatus(to: &p) }
    }

    // MARK: - Capabilities and configuration

    @Test func timeCapabilitiesAndConfig() throws {
        var configuration = TimeConfiguration()
        configuration.autoDetectionEnabled = true
        let value = TimeCapabilitiesAndConfig(
            capabilities: TimeCapabilities(
                user: UserHandle(identifier: 10), configureAutoDetectionEnabledCapability: 40,
                setManualTimeCapability: 30),
            configuration: configuration)
        try Self.check(value, from: .android12) { p, _ in
            Self.strings("android.app.time.TimeCapabilities", to: &p)
            Self.ints(10, 40, 30, to: &p)
            Self.strings("android.app.time.TimeConfiguration", to: &p)
            try p.appendBundle(Bundle(["autoDetectionEnabled": .bool(true)]))
        }
    }

    /// The detector status and the location setting came with Android 14, and
    /// notifications with Android 16.
    @Test func timeZoneCapabilitiesAndConfig() throws {
        var capabilities = TimeZoneCapabilities(
            user: UserHandle(identifier: 10), configureAutoDetectionEnabledCapability: 40,
            configureGeoDetectionEnabledCapability: 30, setManualTimeZoneCapability: 20)
        capabilities.useLocationEnabled = true
        capabilities.configureNotificationsEnabledCapability = 10
        var configuration = TimeZoneConfiguration()
        configuration.geoDetectionEnabled = false
        let value = TimeZoneCapabilitiesAndConfig(
            detectorStatus: Self.detectorStatus, capabilities: capabilities, configuration: configuration)
        try Self.check(value, from: .android12) { p, release in
            if release >= .android14 {
                Self.strings("android.app.time.TimeZoneDetectorStatus", to: &p)
                Self.detectorStatus(to: &p)
            }
            Self.strings("android.app.time.TimeZoneCapabilities", to: &p)
            Self.ints(10, 40, to: &p)
            if release >= .android14 { Self.ints(1, to: &p) }
            Self.ints(30, 20, to: &p)
            if release >= .android16 { Self.ints(10, to: &p) }
            Self.strings("android.app.time.TimeZoneConfiguration", to: &p)
            try p.appendBundle(Bundle(["geoDetectionEnabled": .bool(false)]))
        }
    }

    /// Settings are kept by the names that Java gives them, and one that is
    /// not set is not the same as one that is off.
    @Test func settings() {
        var time = TimeConfiguration()
        #expect(time.autoDetectionEnabled == nil)
        time.autoDetectionEnabled = false
        #expect(time.autoDetectionEnabled == false)
        #expect(time.properties == Bundle(["autoDetectionEnabled": .bool(false)]))
        time.autoDetectionEnabled = nil
        #expect(time.properties.isEmpty)

        var zone = TimeZoneConfiguration()
        zone.autoDetectionEnabled = true
        zone.geoDetectionEnabled = false
        zone.notificationsEnabled = true
        #expect(zone.properties == Bundle([
            "autoDetectionEnabled": .bool(true), "geoDetectionEnabled": .bool(false),
            "notificationsEnabled": .bool(true),
        ]))
        #expect(zone.geoDetectionEnabled == false)
    }
}
