import AIDLCore
@testable import AndroidFramework
import Binder
import Foundation
import Testing

/// `ParceledListSlice`, as `BaseParceledListSlice` writes and reads it.
@Suite struct ParceledListSliceTests {

    private let rects = [Rect(left: 1, top: 2, right: 3, bottom: 4), Rect(left: 5, top: 6, right: 7, bottom: 8)]

    @Test func matchesWriteToParcel() throws {
        var parcel = Parcel()
        try ParceledListSlice(rects).write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(2))
        expected.append("android.graphics.Rect")
        for rect in rects {
            expected.append(Int32(1))
            try rect.write(to: &expected)
        }
        #expect(parcel.bytes == expected.bytes)
        #expect(parcel.objectOffsets.isEmpty)
    }

    @Test func emptyIsCountOnly() async throws {
        var parcel = Parcel()
        try ParceledListSlice().write(to: &parcel)
        #expect(parcel.bytes == [0, 0, 0, 0])
        var reader = parcel.reader()
        let slice = try ParceledListSlice(from: &reader)
        #expect(slice.count == 0 && slice.elementClassName == nil)
        #expect(try await slice.elements(as: Intent.self).isEmpty)
    }

    @Test func receivedSliceDecodesLater() async throws {
        var parcel = Parcel()
        try ParceledListSlice(rects).write(to: &parcel)
        var reader = parcel.reader()
        let slice = try ParceledListSlice(from: &reader)
        #expect(reader.isAtEnd)
        #expect(slice.count == 2)
        #expect(slice.elementClassName == "android.graphics.Rect")
        #expect(try await slice.elements(as: Rect.self) == rects)
        await #expect(throws: ParceledListSliceError.wrongElementType(
            expected: "android.content.Intent", actual: "android.graphics.Rect"
        )) { try await slice.elements(as: Intent.self) }
        #expect(throws: ParceledListSliceError.notWritable) {
            var copy = Parcel()
            try slice.write(to: &copy)
        }
    }

    @Test func longListsUseTheRetriever() async throws {
        // About 1 KB each, so roughly 64 fit inline and the rest are retrieved
        // in batches of about as many.
        let intents = (0 ..< 300).map { Intent(action: String(repeating: "a", count: 1000) + "\($0)") }
        var parcel = Parcel()
        try ParceledListSlice(intents).write(to: &parcel)
        #expect(parcel.objectOffsets.count == 1)
        #expect(parcel.bytes.count < ParceledListSlice.maximumInlineSize + 2048)

        var reader = parcel.reader()
        let slice = try ParceledListSlice(from: &reader)
        #expect(try await slice.elements(as: Intent.self) == intents)
    }

    @Test func retrieverReplyMatchesJava() async throws {
        let intents = (0 ..< 100).map { Intent(action: String(repeating: "b", count: 1000) + "\($0)") }
        var parcel = Parcel()
        try ParceledListSlice(intents).write(to: &parcel)
        // Skip to the retriever: count, class name, then the inline elements.
        var reader = parcel.reader()
        _ = try reader.readInt32()
        _ = try reader.readString()
        var inline = 0
        while try reader.readInt32() != 0 {
            _ = try Intent(from: &reader)
            inline += 1
        }
        let retriever = try #require(try reader.readStrongBinder())

        var request = Parcel()
        request.append(Int32(inline))
        let reply = try await retriever.transact(code: 1, data: request, flags: [])
        var replyReader = reply.reader()
        try replyReader.readException()
        var rest: [Intent] = []
        while rest.count < intents.count - inline, try replyReader.readInt32() != 0 {
            rest.append(try Intent(from: &replyReader))
        }
        #expect(rest == Array(intents[inline...]))
        #expect(replyReader.isAtEnd)
    }

    @Test func rejectsMissingRetriever() async throws {
        var parcel = Parcel()
        parcel.append(Int32(2))
        parcel.append("android.graphics.Rect")
        parcel.append(Int32(1))
        try rects[0].write(to: &parcel)
        parcel.append(Int32(0))
        parcel.appendStrongBinder(nil)
        var reader = parcel.reader()
        let slice = try ParceledListSlice(from: &reader)
        await #expect(throws: ParceledListSliceError.missingRetriever) { try await slice.elements(as: Rect.self) }
    }

    @Test func generatedBindingsUseSlices() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        func write(_ path: String, _ source: String) throws {
            let file = root.appendingPathComponent(path)
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try source.write(to: file, atomically: true, encoding: .utf8)
        }
        try write("android/content/pm/ParceledListSlice.aidl", "package android.content.pm;\n\nparcelable ParceledListSlice<T>;\n")
        try write("android/content/Intent.aidl", "package android.content;\n\nparcelable Intent;\n")
        try write("demo/ISliceService.aidl", """
            package demo;

            import android.content.Intent;
            import android.content.pm.ParceledListSlice;

            interface ISliceService {
                ParceledListSlice list(int count);
                @nullable ParceledListSlice find(String name);
                int send(String label, in ParceledListSlice<Intent> items);
            }

            """)
        let source = root.appendingPathComponent("demo/ISliceService.aidl").path
        let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("GeneratedSliceService.swift")
        #expect(try AIDLCompiler().compile(sourcePath: source, includePaths: [root.path], frameworkParcelables: true)
            == String(contentsOf: fixture, encoding: .utf8))

        let proxy = ISliceServiceProxy(remote: SliceService())
        let listed = try await proxy.list(200).elements(as: Intent.self)
        #expect(listed.map(\.action) == (0 ..< 200).map { SliceService.action($0) })
        #expect(try await proxy.find("missing") == nil)
        #expect(try await proxy.find("rects")?.elements(as: Rect.self) == rects)
        #expect(try await proxy.send("label", ParceledListSlice(listed)) == 200)
    }

    @Test func slicesMustBeReadLast() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root.appendingPathComponent("android/content/pm"), withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: root.appendingPathComponent("demo"), withIntermediateDirectories: true)
        try "package android.content.pm;\n\nparcelable ParceledListSlice<T>;\n"
            .write(to: root.appendingPathComponent("android/content/pm/ParceledListSlice.aidl"), atomically: true, encoding: .utf8)
        let file = root.appendingPathComponent("demo/IBad.aidl")
        try """
            package demo;

            import android.content.pm.ParceledListSlice;

            interface IBad {
                void before(in ParceledListSlice items, int after);
                ParceledListSlice withOutput(out List<String> names);
            }

            """.write(to: file, atomically: true, encoding: .utf8)
        func compile(_ methods: Set<String>) throws {
            _ = try AIDLCompiler().compile(
                sourcePath: file.path, includePaths: [root.path], clientMethods: methods, frameworkParcelables: true
            )
        }
        // A stub would have to read the slice before the next argument.
        #expect(throws: AIDLSwiftGenerationError.self) { try compile([]) }
        // A client only writes it, which is fine.
        try compile(["before"])
        // The proxy reads output arguments after the result.
        #expect(throws: AIDLSwiftGenerationError.self) { try compile(["withOutput"]) }
    }
}

private final class SliceService: ISliceServiceStub, @unchecked Sendable {

    static func action(_ index: Int) -> String { String(repeating: "x", count: 900) + "\(index)" }

    override func list(_ count: Int32) async throws -> ParceledListSlice {
        ParceledListSlice((0 ..< Int(count)).map { Intent(action: Self.action($0)) })
    }

    override func find(_ name: String) async throws -> ParceledListSlice? {
        name == "rects" ? ParceledListSlice([Rect(left: 1, top: 2, right: 3, bottom: 4), Rect(left: 5, top: 6, right: 7, bottom: 8)]) : nil
    }

    override func send(_ label: String, _ items: ParceledListSlice) async throws -> Int32 {
        Int32(try await items.elements(as: Intent.self).count)
    }
}
