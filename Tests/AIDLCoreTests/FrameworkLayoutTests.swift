import AIDLCore
import AndroidFramework
import Binder
import Foundation
import Testing

/// Layouts of the smaller framework parcelables, byte for byte against what
/// their Java `writeToParcel` writes.
@Suite struct FrameworkLayoutTests {

    @Test func inputConnectionCommandHeader() throws {
        var expected = Parcel()
        expected.append(Int32(12))
        try expectLayout(InputConnectionCommandHeader(sessionID: 12), expected)
    }

    @Test func autofillIdForms() throws {
        var plain = Parcel()
        plain.append(Int32(5))
        plain.append(Int32(0))
        try expectLayout(AutofillId(viewID: 5), plain)

        var session = Parcel()
        session.append(Int32(5))
        session.append(Int32(0x4 | 0x1))
        session.append(Int32(9))
        session.append(Int32(3))
        try expectLayout(AutofillId(viewID: 5, sessionID: 9, virtualID: .int(3)), session)

        var long = Parcel()
        long.append(Int32(5))
        long.append(Int32(0x2))
        long.append(Int64(1) << 40)
        try expectLayout(AutofillId(viewID: 5, virtualID: .long(1 << 40)), long)

        // Flag bits this type does not know survive a round trip.
        var unknown = Parcel()
        unknown.append(Int32(5))
        unknown.append(Int32(0x100))
        var reader = unknown.reader()
        var written = Parcel()
        try AutofillId(from: &reader).write(to: &written)
        #expect(written.bytes == unknown.bytes)
    }

    @Test func workSourceWithChains() throws {
        let source = WorkSource(
            uids: [10_001, 10_002], names: ["a", nil],
            chains: [.init(uids: [1000], tags: ["system"])]
        )
        var expected = Parcel()
        expected.append(Int32(2))
        expected.append(Int32(2)); expected.append(Int32(10_001)); expected.append(Int32(10_002))
        expected.append(Int32(2)); expected.append("a"); expected.appendNullString()
        expected.append(Int32(1))  // chain count
        expected.append(Int32(1))  // writeParcelableList count
        expected.append("android.os.WorkSource$WorkChain")
        expected.append(Int32(1))
        expected.append(Int32(1)); expected.append(Int32(1000))
        expected.append(Int32(1)); expected.append("system")
        try expectLayout(source, expected)

        var noChains = Parcel()
        noChains.append(Int32(0)); noChains.append(Int32(0)); noChains.append(Int32(-1)); noChains.append(Int32(-1))
        try expectLayout(WorkSource(), noChains)
    }

    @Test func workSourceReadsOversizedJavaArrays() throws {
        // Java's arrays grow ahead of the count.
        var parcel = Parcel()
        parcel.append(Int32(1))
        parcel.append(Int32(4)); for uid in [10_001, 0, 0, 0] as [Int32] { parcel.append(uid) }
        parcel.append(Int32(-1))
        parcel.append(Int32(-1))
        var reader = parcel.reader()
        #expect(try WorkSource(from: &reader) == WorkSource(uids: [10_001]))

        var tooMany = Parcel()
        tooMany.append(Int32(3))
        tooMany.append(Int32(1)); tooMany.append(Int32(10_001))
        reader = tooMany.reader()
        #expect(throws: ParcelError.self) { try WorkSource(from: &reader) }

        var wrongClass = Parcel()
        wrongClass.append(Int32(0)); wrongClass.append(Int32(0)); wrongClass.append(Int32(-1))
        wrongClass.append(Int32(1)); wrongClass.append(Int32(1)); wrongClass.append("android.os.Other")
        reader = wrongClass.reader()
        #expect(throws: ParcelError.self) { try WorkSource(from: &reader) }
    }

    @Test func uriIsAStringUri() throws {
        var parcel = Parcel()
        try Uri("http:").write(to: &parcel)
        #expect(Array(parcel.bytes) == [1, 0, 0, 0, 5, 0, 0, 0, 0x68, 0x74, 0x74, 0x70, 0x3A, 0, 0, 0])

        // Opaque and hierarchical kinds read back from the same text.
        for type: Int32 in [2, 3] {
            var other = Parcel()
            other.append(type)
            other.append(Int32(5))
            other.append(bitPattern: UInt32(0x7074_7468))  // "http"
            other.append(bitPattern: UInt32(0x0000_003A))  // ":", NUL
            var reader = other.reader()
            #expect(try Uri(from: &reader) == "http:")
        }

        var null = Parcel()
        null.append(Int32(0))
        var reader = null.reader()
        #expect(throws: ParcelError.self) { try Uri(from: &reader) }
    }

    @Test func charSequenceIsUnstyledText() throws {
        var parcel = Parcel()
        try AndroidFramework.CharSequence("hé").write(to: &parcel)
        #expect(Array(parcel.bytes) == [1, 0, 0, 0, 3, 0, 0, 0, 0x68, 0xC3, 0xA9, 0])
        var reader = parcel.reader()
        #expect(try AndroidFramework.CharSequence(from: &reader) == "hé")

        var styled = Parcel()
        styled.append(Int32(0))
        reader = styled.reader()
        #expect(throws: ParcelError.self) { try AndroidFramework.CharSequence(from: &reader) }
    }

    @Test func generatedBindingsUseBuiltinCharSequence() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("demo/ITextService.aidl")
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try """
            package demo;
            interface ITextService {
                CharSequence echo(in CharSequence text);
                @nullable CharSequence find(String key);
                List<CharSequence> lines();
            }

            """.write(to: file, atomically: true, encoding: .utf8)
        let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("GeneratedTextService.swift")
        #expect(try AIDLCompiler().compile(sourcePath: file.path, frameworkParcelables: true)
            == String(contentsOf: fixture, encoding: .utf8))
        #expect(throws: AIDLSwiftGenerationError.self) { try AIDLCompiler().compile(sourcePath: file.path) }

        let proxy = ITextServiceProxy(remote: TextService())
        #expect(try await proxy.echo("hello") == "hello")
        #expect(try await proxy.find("missing") == nil)
        #expect(try await proxy.lines() == ["one", "two"])
    }

    private func expectLayout<Value: BinderParcelable & Equatable>(_ value: Value, _ expected: Parcel) throws {
        var parcel = Parcel()
        try value.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes, "\(Value.self) layout")
        var reader = parcel.reader()
        #expect(try Value(from: &reader) == value)
        #expect(reader.isAtEnd)
    }
}

private final class TextService: ITextServiceStub, @unchecked Sendable {
    override func echo(_ text: AndroidFramework.CharSequence) async throws -> AndroidFramework.CharSequence { text }
    override func find(_ key: String) async throws -> AndroidFramework.CharSequence? { nil }
    override func lines() async throws -> [AndroidFramework.CharSequence] { ["one", "two"] }
}

/// `PersistableBundle`, `PrintJobId` and `StatusCode`.
@Suite struct MoreFrameworkLayoutTests {

    @Test func persistableBundleSharesBundleLayout() throws {
        let values: [String: AndroidFramework.Bundle.Value] = [
            "count": .int(3), "name": .string("job"),
            "nested": .persistableBundle(AndroidFramework.Bundle(["flag": .bool(true)])),
        ]
        var persistable = Parcel()
        try PersistableBundle(values).write(to: &persistable)
        var bundle = Parcel()
        try AndroidFramework.Bundle(values).write(to: &bundle)
        #expect(persistable.bytes == bundle.bytes)
        var reader = persistable.reader()
        #expect(try PersistableBundle(from: &reader) == PersistableBundle(values))
        #expect(reader.isAtEnd)

        var empty = Parcel()
        try PersistableBundle().write(to: &empty)
        #expect(empty.bytes == [0, 0, 0, 0])
    }

    @Test func printJobIdIsAString() throws {
        var parcel = Parcel()
        try PrintJobId("a1").write(to: &parcel)
        var expected = Parcel()
        expected.append("a1")
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try PrintJobId(from: &reader) == PrintJobId("a1"))

        var null = Parcel()
        null.appendNullString()
        reader = null.reader()
        #expect(throws: ParcelError.self) { try PrintJobId(from: &reader) }
    }

    @Test func statusCodeIsAnInt() throws {
        var parcel = Parcel()
        try StatusCode.requestTimeout.write(to: &parcel)
        #expect(parcel.bytes == [7, 0, 0, 0])
        var unknown = Parcel()
        unknown.append(Int32(99))
        var reader = unknown.reader()
        #expect(try StatusCode(from: &reader).rawValue == 99)
    }
}

/// `AppPredictionSessionId`, `IntentSender` and `PrinterId`.
@Suite struct PrintAndPredictionLayoutTests {

    @Test func appPredictionSessionId() throws {
        var parcel = Parcel()
        try AppPredictionSessionId(id: "s1", userID: 10).write(to: &parcel)
        var expected = Parcel()
        expected.append("s1")
        expected.append(Int32(10))
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try AppPredictionSessionId(from: &reader) == AppPredictionSessionId(id: "s1", userID: 10))
    }

    @Test func intentSenderIsItsTarget() throws {
        let target = BinderStub(descriptor: "android.content.IIntentSender")
        var parcel = Parcel()
        try IntentSender(PendingIntent(target: target)).write(to: &parcel)
        var expected = Parcel()
        expected.appendStrongBinder(target)
        #expect(parcel == expected)
        var reader = parcel.reader()
        #expect(try IntentSender(from: &reader) == IntentSender(target: target))

        var null = Parcel()
        null.appendStrongBinder(nil)
        reader = null.reader()
        #expect(throws: ParcelError.self) { try IntentSender(from: &reader) }
    }

    @Test func printerIdWritesItsServiceAsAParcelable() throws {
        let service = ComponentName(packageName: "com.example", className: "com.example.PrintService")
        let printer = PrinterId(serviceName: service, localID: "printer-1")
        var parcel = Parcel()
        try printer.write(to: &parcel)
        var expected = Parcel()
        expected.append("android.content.ComponentName")
        expected.append("com.example")
        expected.append("com.example.PrintService")
        expected.append("printer-1")
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try PrinterId(from: &reader) == printer)

        // A null parcelable (null class name) is rejected, as Java does.
        var null = Parcel()
        null.appendNullString()
        reader = null.reader()
        #expect(throws: ParcelError.self) { try PrinterId(from: &reader) }
    }
}
