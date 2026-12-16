@testable import AndroidFramework
import Binder
import Testing

/// The `android.service.settings.preferences` types, against field lists taken
/// from Android 16's Java `writeToParcel`.
@Suite struct SettingsPreferenceTypeTests {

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

    private static func strings(_ values: String?..., to parcel: inout Parcel) {
        for value in values { if let value { parcel.append(value) } else { parcel.appendNullString() } }
    }

    /// A `writeStringArray` or `writeStringList`.
    private static func list(_ values: [String], to parcel: inout Parcel) {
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

    private static let launch = Intent(action: "android.settings.SETTINGS")
    private static let extras = Bundle(["n": .int(7)])
    private static let metadata = SettingsPreferenceMetadata(
        key: "wifi", screenKey: "network", title: "Wi-Fi", breadcrumbs: ["Network", "Internet"], readPermissions: ["r"],
        writePermissions: [], isEnabled: true, isAvailable: false, isWritable: true, isRestricted: false,
        writeSensitivity: 2, launchIntent: launch, extras: extras)

    private static func metadata(to p: inout Parcel) throws {
        utf8("wifi", "network", "Wi-Fi", nil, to: &p)
        list(["Network", "Internet"], to: &p)
        list(["r"], to: &p)
        list([], to: &p)
        ints(1, 0, 1, 0, 2, to: &p)
        strings("android.content.Intent", to: &p)
        try launch.write(to: &p)
        try p.appendBundle(extras)
    }

    private static let valueClass = "android.service.settings.preferences.SettingsPreferenceValue"

    @Test func values() throws {
        try Self.check(SettingsPreferenceValue.bool(true), from: .android16) { p, _ in Self.ints(0, 1, to: &p) }
        try Self.check(SettingsPreferenceValue.long(1 << 40), from: .android16) { p, _ in
            Self.ints(1, to: &p)
            p.append(Int64(1 << 40))
        }
        try Self.check(SettingsPreferenceValue.double(0.5), from: .android16) { p, _ in
            Self.ints(2, to: &p)
            p.append(Int64(bitPattern: 0.5.bitPattern))
        }
        try Self.check(SettingsPreferenceValue.string("on"), from: .android16) { p, _ in
            Self.ints(3, to: &p)
            Self.strings("on", to: &p)
        }
        try Self.check(SettingsPreferenceValue.int(-5), from: .android16) { p, _ in Self.ints(4, -5, to: &p) }
        var parcel = Parcel()
        Self.ints(5, 0, to: &parcel)
        var reader = parcel.reader()
        #expect(throws: SettingsPreferenceValueError.unknownType(5)) { try SettingsPreferenceValue(from: &reader) }
    }

    @Test func getValue() throws {
        try Self.check(GetValueRequest(screenKey: "network", preferenceKey: "wifi"), from: .android16) { p, _ in
            Self.utf8("network", "wifi", to: &p)
        }
        let result = GetValueResult(resultCode: 0, value: .bool(true), metadata: Self.metadata)
        try Self.check(result, from: .android16) { p, _ in
            Self.ints(0, to: &p)
            Self.strings(Self.valueClass, to: &p)
            Self.ints(0, 1, to: &p)
            Self.strings("android.service.settings.preferences.SettingsPreferenceMetadata", to: &p)
            try Self.metadata(to: &p)
        }
        try Self.check(GetValueResult(resultCode: 2), from: .android16) { p, _ in
            Self.ints(2, to: &p)
            Self.strings(nil, nil, to: &p)
        }
    }

    @Test func setValue() throws {
        let request = SetValueRequest(screenKey: "network", preferenceKey: "wifi", preferenceValue: .int(3))
        try Self.check(request, from: .android16) { p, _ in
            Self.utf8("network", "wifi", to: &p)
            Self.strings(Self.valueClass, to: &p)
            Self.ints(4, 3, to: &p)
        }
        try Self.check(SetValueResult(resultCode: 9), from: .android16) { p, _ in Self.ints(9, to: &p) }
    }

    @Test func metadata() throws {
        try Self.check(MetadataRequest(), from: .android16) { _, _ in }
        try Self.check(MetadataResult(resultCode: 0, metadataList: [Self.metadata]), from: .android16) { p, _ in
            Self.ints(0, 1, 1, to: &p)
            try Self.metadata(to: &p)
        }
    }
}
