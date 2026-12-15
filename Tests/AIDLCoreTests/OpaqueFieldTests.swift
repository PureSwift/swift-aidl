import AIDLCore
@testable import AndroidFramework
import Binder
import Foundation
import SystemPackage
import Testing

/// Registered opaque parcelables as fields of structured parcelables and
/// unions.
@Suite struct OpaqueFieldTests {

    private static let sources = [
        "Account.aidl": """
            package android.accounts;
            parcelable Account;

            """,
        "Attachment.aidl": """
            package demo;
            import android.accounts.Account;
            parcelable Attachment {
                int id;
                Account owner;
                @nullable ParcelFileDescriptor file;
                Account[] readers;
                String note = "none";
            }

            """,
        "AttachmentBox.aidl": """
            package demo;
            import android.accounts.Account;
            import demo.Attachment;
            parcelable AttachmentBox {
                Attachment first;
                int count;
                Map<String, Account> owners;
            }

            """,
        "IAttachmentService.aidl": """
            package demo;
            import android.accounts.Account;
            import demo.AttachmentBox;
            interface IAttachmentService {
                Map<String, Account> owners(in AttachmentBox box);
            }

            """,
        "AttachmentChoice.aidl": """
            package demo;
            import android.accounts.Account;
            union AttachmentChoice {
                int id;
                Account owner;
            }

            """,
    ]

    /// Write the sources, and `extra` ones of the `demo` package, to a new root.
    private static func root(_ extra: [String: String] = [:]) throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        for (name, source) in sources.merging(extra, uniquingKeysWith: { $1 }) {
            let package = root.appendingPathComponent(name == "Account.aidl" ? "android/accounts" : "demo", isDirectory: true)
            try FileManager.default.createDirectory(at: package, withIntermediateDirectories: true)
            try source.write(to: package.appendingPathComponent(name), atomically: true, encoding: .utf8)
        }
        return root
    }

    private static func compile(_ name: String, in root: URL, framework: Bool = true) throws -> String {
        try AIDLCompiler().compile(
            sourcePath: root.appendingPathComponent("demo/\(name).aidl").path, includePaths: [root.path],
            frameworkParcelables: framework
        )
    }

    @Test(arguments: ["Attachment", "AttachmentBox", "AttachmentChoice", "IAttachmentService"])
    func generatesOpaqueFields(name: String) throws {
        let root = try Self.root()
        defer { try? FileManager.default.removeItem(at: root) }
        let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("Generated\(name == "IAttachmentService" ? "AttachmentService" : name).swift")
        #expect(try Self.compile(name, in: root) == String(contentsOf: fixture, encoding: .utf8))
        #expect(throws: AIDLSwiftGenerationError.self) { try Self.compile(name, in: root, framework: false) }
    }

    @Test func rejectsSliceFields() throws {
        let root = try Self.root(["Page.aidl": """
            package demo;
            import android.content.pm.ParceledListSlice;
            parcelable Page {
                ParceledListSlice items;
            }

            """])
        defer { try? FileManager.default.removeItem(at: root) }
        let package = root.appendingPathComponent("android/content/pm", isDirectory: true)
        try FileManager.default.createDirectory(at: package, withIntermediateDirectories: true)
        try "package android.content.pm;\nparcelable ParceledListSlice<T>;\n"
            .write(to: package.appendingPathComponent("ParceledListSlice.aidl"), atomically: true, encoding: .utf8)
        #expect(throws: AIDLSwiftGenerationError.self) { try Self.compile("Page", in: root) }
    }

    private let owner = Account(name: "a", type: "t")

    @Test func matchesTheAIDLLayout() throws {
        var payload = Parcel()
        payload.append(Int32(7))
        payload.append(Int32(1)); try owner.write(to: &payload)
        payload.append(Int32(0))  // no file
        payload.append(Int32(1)); payload.append(Int32(1)); try owner.write(to: &payload)
        payload.append("n")
        var expected = Parcel()
        expected.append(Int32(payload.bytes.count + 4))
        expected.appendRaw(payload.bytes)

        var parcel = Parcel()
        try Attachment(id: 7, owner: owner, readers: [owner], note: "n").write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        parcel.append(Int32(99))
        var reader = parcel.reader()
        let read = try Attachment(from: &reader)
        #expect(read.id == 7 && read.owner == owner && read.file == nil && read.readers == [owner] && read.note == "n")
        #expect(try reader.readInt32() == 99)
    }

    @Test func respectsTheWrittenSize() throws {
        // An older sender's value ends after the owner.
        var payload = Parcel()
        payload.append(Int32(7))
        payload.append(Int32(0))
        var parcel = Parcel()
        parcel.append(Int32(payload.bytes.count + 4))
        parcel.appendRaw(payload.bytes)
        parcel.append(Int32(99))
        var reader = parcel.reader()
        let older = try Attachment(from: &reader)
        #expect(older.id == 7 && older.owner == nil && older.readers.isEmpty && older.note == "none")
        #expect(try reader.readInt32() == 99)

        // A newer sender's value has a field this one lacks.
        var empty = Parcel()
        try AttachmentBox(count: 3).write(to: &empty)
        var body = empty.bytes
        let size = Int32(body.count + 4)
        body.replaceSubrange(0 ..< 4, with: withUnsafeBytes(of: size.littleEndian, Array.init))
        var extended = Parcel()
        extended.appendRaw(body)
        extended.append(Int32(123))
        extended.append(Int32(99))
        var extendedReader = extended.reader()
        #expect(try AttachmentBox(from: &extendedReader).count == 3)
        #expect(try extendedReader.readInt32() == 99)

        // A size past the end of the parcel, and one that ends inside a field.
        for size: Int32 in [4096, 12] {
            var bytes = expectedBytes()
            bytes.replaceSubrange(0 ..< 4, with: withUnsafeBytes(of: size.littleEndian, Array.init))
            var bad = Parcel()
            bad.appendRaw(bytes)
            var badReader = bad.reader()
            #expect(throws: ParcelError.self) { try Attachment(from: &badReader) }
        }
    }

    private func expectedBytes() -> [UInt8] {
        var parcel = Parcel()
        try? Attachment(id: 7, owner: owner).write(to: &parcel)
        return parcel.bytes
    }

    /// Descriptors must be recorded in the outer parcel, at any depth.
    @Test func keepsDescriptors() throws {
        let (read, write) = try FileDescriptor.pipe()
        defer { try? read.close(); try? write.close() }
        let attachment = Attachment(id: 1, owner: owner, file: ParcelFileDescriptor(read), note: "n")
        var parcel = Parcel()
        try AttachmentBox(first: attachment, count: 2).write(to: &parcel)
        #expect(parcel.objectOffsets.count == 1)
        var reader = parcel.reader()
        #expect(try reader.readInt32() == Int32(parcel.bytes.count))
        reader = parcel.reader()
        let box = try AttachmentBox(from: &reader)
        #expect(reader.isAtEnd)
        #expect(box.first.file == ParcelFileDescriptor(read) && box.first.note == "n" && box.count == 2)
    }

    @Test func mapsHoldOpaqueValues() async throws {
        let other = Account(name: "b", type: "t")
        let box = AttachmentBox(count: 1, owners: ["y": other, "x": owner])
        var parcel = Parcel()
        try box.write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(0))  // the size, replaced below
        expected.append(Int32(1)); try box.first.write(to: &expected)
        expected.append(Int32(1)); expected.append(Int32(2))
        for (key, account) in [("x", owner), ("y", other)] {
            expected.append(key); expected.append(Int32(1)); try account.write(to: &expected)
        }
        #expect(parcel.bytes.dropFirst(4) == expected.bytes.dropFirst(4))
        let proxy = IAttachmentServiceProxy(remote: AttachmentService())
        #expect(try await proxy.owners(box) == ["x": owner, "y": other])
    }

    @Test func unionsHoldOpaqueVariants() throws {
        var parcel = Parcel()
        try AttachmentChoice.owner(owner).write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(1)); expected.append(Int32(1)); try owner.write(to: &expected)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        guard case .owner(owner) = try AttachmentChoice(from: &reader) else {
            Issue.record("expected the owner")
            return
        }
    }
}

private final class AttachmentService: IAttachmentServiceStub, @unchecked Sendable {
    override func owners(_ box: AttachmentBox) async throws -> [String: Account] { box.owners }
}
