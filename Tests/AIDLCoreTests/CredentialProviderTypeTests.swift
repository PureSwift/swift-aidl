@testable import AndroidFramework
import Binder
import Testing

/// The `android.service.credentials` types, which credential providers
/// receive and answer with, against field lists taken from each release's Java
/// `writeToParcel`.
@Suite struct CredentialProviderTypeTests {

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
    private static let app = CallingAppInfo(
        packageName: "com.example",
        signingInfo: SigningInfo(.init(signatures: [Signature([1, 2, 3, 4])], signatureSchemeVersion: 3)),
        origin: "https://example.com")

    /// The calling app, after the marker that says there is one.
    private static func app(to p: inout Parcel) {
        ints(1, to: &p)
        utf8("com.example", to: &p)
        // Signing details that are known: one signature, scheme 3, no public
        // keys and no past certificates.
        ints(1, 0, 1, 1, 4, 0x0403_0201, 3, -1, -1, to: &p)
        utf8("https://example.com", to: &p)
    }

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

    /// `writeParcelable` of a `ParceledListSlice` with one element.
    private static func one(_ name: String, to p: inout Parcel, _ element: (inout Parcel) throws -> Void) rethrows {
        strings("android.content.pm.ParceledListSlice", to: &p)
        ints(1, to: &p)
        strings("android.service.credentials." + name, to: &p)
        ints(1, to: &p)
        try element(&p)
    }

    @Test func callingAppInfo() throws {
        try Self.check(CallingAppInfo(packageName: "a", signingInfo: SigningInfo()), from: .android14) { p, _ in
            Self.utf8("a", to: &p)
            Self.ints(1, 1, to: &p)
            Self.utf8(nil, to: &p)
        }
    }

    @Test func beginGetCredentialRequest() throws {
        let request = BeginGetCredentialRequest(
            options: [BeginGetCredentialOption(id: "0", type: Self.type, candidateQueryData: Self.data)],
            callingAppInfo: Self.app)
        try Self.check(request, from: .android14) { p, _ in
            Self.app(to: &p)
            Self.ints(1, 1, to: &p)
            Self.utf8(Self.type, to: &p)
            try p.appendBundle(Self.data)
            Self.utf8("0", to: &p)
        }
        try Self.check(BeginGetCredentialRequest(options: []), from: .android14) { p, _ in
            Self.ints(0, 0, to: &p)
        }
    }

    @Test func beginCreateCredentialRequest() throws {
        let request = BeginCreateCredentialRequest(type: Self.type, data: Self.data, callingAppInfo: Self.app)
        try Self.check(request, from: .android14) { p, _ in
            Self.app(to: &p)
            Self.utf8(Self.type, to: &p)
            try p.appendBundle(Self.data)
        }
    }

    @Test func clearCredentialStateRequest() throws {
        let request = CredentialProviderClearCredentialStateRequest(callingAppInfo: Self.app, data: Self.data)
        try Self.check(request, from: .android14) { p, _ in
            Self.app(to: &p)
            try p.appendBundle(Self.data)
        }
    }

    @Test func beginCreateCredentialResponse() throws {
        let response = BeginCreateCredentialResponse(
            createEntries: [CreateEntry(slice: Self.slice)], remoteCreateEntry: RemoteEntry(slice: Self.slice))
        try Self.check(response, from: .android14) { p, release in
            try Self.one("CreateEntry", to: &p) {
                Self.ints(1, to: &$0)
                try Self.slice(to: &$0, release)
            }
            Self.ints(1, 1, to: &p)
            try Self.slice(to: &p, release)
        }
        try Self.check(BeginCreateCredentialResponse(), from: .android14) { p, _ in
            Self.strings("android.content.pm.ParceledListSlice", to: &p)
            Self.ints(0, 0, to: &p)
        }
    }

    @Test func beginGetCredentialResponse() throws {
        let response = BeginGetCredentialResponse(
            credentialEntries: [
                CredentialEntry(type: Self.type, slice: Self.slice, beginGetCredentialOptionId: "0")
            ],
            actions: [CredentialProviderAction(slice: Self.slice)])
        try Self.check(response, from: .android14) { p, release in
            try Self.one("CredentialEntry", to: &p) {
                Self.utf8(Self.type, to: &$0)
                Self.ints(1, to: &$0)
                try Self.slice(to: &$0, release)
                Self.utf8("0", to: &$0)
            }
            Self.strings("android.content.pm.ParceledListSlice", to: &p)
            Self.ints(0, to: &p)
            try Self.one("Action", to: &p) {
                Self.ints(1, to: &$0)
                try Self.slice(to: &$0, release)
            }
            Self.ints(0, to: &p)
        }
    }

    /// Entries past 64 KB stay with the sender, and the fields after them are
    /// still read.
    @Test func fetchesEntriesThatDidNotFit() async throws {
        let entries = (0 ..< 200).map {
            CredentialEntry(type: String(repeating: "t", count: 1000), slice: Self.slice, beginGetCredentialOptionId: "\($0)")
        }
        let actions = [CredentialProviderAction(slice: Self.slice)]
        let response = BeginGetCredentialResponse(
            credentialEntries: entries, authenticationActions: actions, actions: actions,
            remoteCredentialEntry: RemoteEntry(slice: Self.slice))
        var parcel = Parcel()
        try response.write(to: &parcel)
        var reader = parcel.reader()
        let read = try BeginGetCredentialResponse(from: &reader)
        #expect(reader.isAtEnd)
        #expect(read.hasMoreEntries)
        #expect(!read.credentialEntries.isEmpty && read.credentialEntries.count < entries.count)
        #expect(read.remoteCredentialEntry == response.remoteCredentialEntry)
        #expect(try await read.allCredentialEntries() == entries)
        #expect(try await read.allAuthenticationActions() == actions)
        #expect(try await read.allActions() == actions)
    }

    @Test func rejectsAnotherKindOfList() throws {
        var parcel = Parcel()
        Self.strings("android.os.Bundle", to: &parcel)
        var reader = parcel.reader()
        #expect(throws: ParcelableClassError(
            expected: "android.content.pm.ParceledListSlice", actual: "android.os.Bundle")
        ) { try BeginCreateCredentialResponse(from: &reader) }
    }

    @Test func clearRequestsHaveDifferentSwiftNames() {
        #expect(CredentialProviderClearCredentialStateRequest.javaClassName
            == "android.service.credentials.ClearCredentialStateRequest")
        #expect(ClearCredentialStateRequest.javaClassName == "android.credentials.ClearCredentialStateRequest")
    }
}
