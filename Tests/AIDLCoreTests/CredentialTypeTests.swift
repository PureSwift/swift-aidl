@testable import AndroidFramework
import Binder
import Testing

/// `android.app.slice.Slice` and the `android.credentials` types, against
/// field lists taken from each release's Java `writeToParcel`.
@Suite struct CredentialTypeTests {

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

    private static let type = "android.credentials.TYPE_PASSWORD_CREDENTIAL"
    private static let data = Bundle(["id": .string("x")])
    private static let more = Bundle(["n": .int(7)])

    // MARK: - Slices

    private static let slice = Slice(
        uri: "", spec: SliceSpec(type: "PasswordCredentialEntry", revision: 1),
        items: [Slice.Item(.text("Jane"), hints: ["title"])])

    /// Before each item, if there is a marker.
    private static func marker(to p: inout Parcel, _ release: AndroidRelease) {
        if release >= .android16 { ints(1, to: &p) }
    }

    private static func slice(to p: inout Parcel, _ release: AndroidRelease) throws {
        list([], to: &p)
        ints(1, to: &p)
        marker(to: &p, release)
        list(["title"], to: &p)
        strings("text", nil, to: &p)
        try p.appendCharSequence("Jane")
        ints(1, to: &p)
        utf8("", to: &p)
        ints(1, to: &p)
        strings("PasswordCredentialEntry", to: &p)
        ints(1, to: &p)
    }

    @Test func sliceWithEveryFormat() throws {
        let intent = PendingIntent(target: BinderStub(descriptor: "android.content.IIntentSender"))
        let icon = Icon(.resource(packageName: "com.example", id: 3))
        let input = RemoteInput(resultKey: "reply")
        let slice = Slice(
            uri: "content://com.example/slice", spec: nil,
            items: [
                Slice.Item(.slice(Self.slice), hints: ["list_item", "large"]),
                Slice.Item(.text("Hi"), subtype: "message"),
                Slice.Item(.image(icon)),
                Slice.Item(.action(intent, Self.slice), subtype: "toggle"),
                Slice.Item(.int(-5), subtype: "color"),
                Slice.Item(.long(1 << 40), subtype: "millis"),
                Slice.Item(.remoteInput(input)),
                Slice.Item(.bundle(Self.data)),
            ],
            hints: ["list"])
        try Self.check(slice, from: .android11) { p, release in
            func item(_ hints: [String], _ format: String, _ subtype: String?) {
                Self.marker(to: &p, release)
                Self.list(hints, to: &p)
                Self.strings(format, subtype, to: &p)
            }
            Self.list(["list"], to: &p)
            Self.ints(8, to: &p)
            item(["list_item", "large"], "slice", nil)
            try Self.slice(to: &p, release)
            item([], "text", "message")
            try p.appendCharSequence("Hi")
            item([], "image", nil)
            try icon.write(to: &p)
            item([], "action", "toggle")
            p.appendStrongBinder(intent.target)
            try Self.slice(to: &p, release)
            item([], "int", "color")
            Self.ints(-5, to: &p)
            item([], "long", "millis")
            Self.longs(1 << 40, to: &p)
            item([], "input", nil)
            try input.write(to: &p)
            item([], "bundle", nil)
            try p.appendBundle(Self.data)
            Self.ints(1, to: &p)
            Self.utf8("content://com.example/slice", to: &p)
            Self.ints(0, to: &p)
        }
    }

    /// Java reads a format up to its slash.
    @Test func sliceFormats() throws {
        var item = Slice.Item(.int(1))
        item.formatSuffix = "/x/y"
        try Self.check(item, from: .android11) { p, _ in
            Self.list([], to: &p)
            Self.strings("int/x/y", nil, to: &p)
            Self.ints(1, to: &p)
        }
        for format in ["video", nil] {
            var parcel = Parcel()
            Self.list([], to: &parcel)
            Self.strings(format, nil, to: &parcel)
            var reader = parcel.reader()
            #expect(throws: SliceError.unknownFormat(format)) { try Slice.Item(from: &reader) }
        }
    }

    // MARK: - Requests and responses

    @Test func clearAndCreate() throws {
        try Self.check(ClearCredentialStateRequest(data: Self.data), from: .android14) { p, _ in
            try p.appendBundle(Self.data)
        }
        try Self.check(CreateCredentialResponse(data: Self.data), from: .android14) { p, _ in
            try p.appendBundle(Self.data)
        }
        let request = CreateCredentialRequest(
            type: Self.type, credentialData: Self.data, candidateQueryData: Self.more, isSystemProviderRequired: true,
            alwaysSendAppInfoToProvider: false, origin: "https://example.com")
        try Self.check(request, from: .android14) { p, _ in
            Self.utf8(Self.type, to: &p)
            try p.appendBundle(Self.data)
            try p.appendBundle(Self.more)
            Self.ints(1, 0, to: &p)
            Self.utf8("https://example.com", to: &p)
        }
    }

    /// Java does not allow a null bundle.
    @Test func nullData() {
        var parcel = Parcel()
        parcel.append(Int32(-1))
        var reader = parcel.reader()
        #expect(throws: ParcelError.invalidLength(-1)) { try ClearCredentialStateRequest(from: &reader) }
    }

    @Test func descriptions() throws {
        let description = CredentialDescription(
            type: Self.type, supportedElementKeys: ["a", "b"],
            credentialEntries: [
                CredentialEntry(type: Self.type, slice: Self.slice),
                CredentialEntry(type: Self.type, slice: Self.slice, beginGetCredentialOptionId: "option"),
            ])
        func expected(_ p: inout Parcel, _ release: AndroidRelease) throws {
            Self.ints(1, 1, to: &p)
            Self.utf8(Self.type, to: &p)
            Self.list(["a", "b"], to: &p)
            Self.ints(2, to: &p)
            for option in [nil, "option"] {
                Self.ints(1, to: &p)
                Self.utf8(Self.type, to: &p)
                Self.ints(1, to: &p)
                try Self.slice(to: &p, release)
                Self.utf8(option, to: &p)
            }
        }
        try Self.check(
            RegisterCredentialDescriptionRequest(credentialDescriptions: [description]), from: .android14,
            expected: expected)
        try Self.check(
            UnregisterCredentialDescriptionRequest(credentialDescriptions: [description]), from: .android14,
            expected: expected)
    }

    @Test func prepareGetCredentialResponse() throws {
        let intent = PendingIntent(target: BinderStub(descriptor: "android.content.IIntentSender"))
        let response = PrepareGetCredentialResponseInternal(
            hasQueryApiPermission: true, credentialResultTypes: [Self.type], hasAuthenticationResults: false,
            hasRemoteResults: true, pendingIntent: intent)
        try Self.check(response, from: .android14) { p, _ in
            Self.ints(1, 1, 0, to: &p)
            Self.strings(Self.type, to: &p)
            Self.ints(0, 1, 1, to: &p)
            p.appendStrongBinder(intent.target)
        }
        try Self.check(PrepareGetCredentialResponseInternal(hasQueryApiPermission: false), from: .android14) { p, _ in
            Self.ints(0, -1, 0, 0, 0, to: &p)
        }
    }

    @Test func candidateCredentials() throws {
        let pending = PendingIntent(target: BinderStub(descriptor: "android.content.IIntentSender"))
        let extras = Intent(action: "extras"), picker = Intent(action: "picker")
        let provider = ComponentName(packageName: "com.example", className: "com.example.Provider")
        let data = CredentialSelection.GetCredentialProviderData(
            providerFlattenedComponentName: "com.example/.Provider",
            credentialEntries: [
                .init(
                    key: "credential", subkey: "0", slice: Self.slice, pendingIntent: pending,
                    frameworkExtrasIntent: extras)
            ],
            actionChips: [.init(key: "action", subkey: "1", slice: Self.slice)],
            authenticationEntries: [
                .init(key: "auth", subkey: "2", status: 2, slice: Self.slice, frameworkExtrasIntent: extras)
            ],
            remoteEntry: .init(key: "remote", subkey: "3", slice: Self.slice))
        let response = GetCandidateCredentialsResponse(
            candidateProviderDataList: [data], intent: picker, primaryProviderComponentName: provider)
        try Self.check(response, from: .android15) { p, release in
            Self.ints(1, 1, to: &p)
            Self.utf8("com.example/.Provider", to: &p)
            Self.ints(1, 1, to: &p)
            Self.utf8("credential", "0", to: &p)
            Self.ints(1, to: &p)
            try Self.slice(to: &p, release)
            Self.ints(1, to: &p)
            p.appendStrongBinder(pending.target)
            Self.ints(1, to: &p)
            try extras.write(to: &p)
            Self.ints(1, 1, to: &p)
            Self.utf8("action", "1", to: &p)
            Self.ints(1, to: &p)
            try Self.slice(to: &p, release)
            Self.ints(0, 0, to: &p)
            Self.ints(1, 1, to: &p)
            Self.utf8("auth", "2", to: &p)
            Self.ints(2, 1, to: &p)
            try Self.slice(to: &p, release)
            Self.ints(1, to: &p)
            try extras.write(to: &p)
            Self.ints(1, to: &p)
            Self.utf8("remote", "3", to: &p)
            Self.ints(1, to: &p)
            try Self.slice(to: &p, release)
            Self.ints(0, 0, to: &p)
            Self.ints(1, to: &p)
            try picker.write(to: &p)
            Self.ints(1, to: &p)
            Self.strings("com.example", "com.example.Provider", to: &p)
        }
    }
}
