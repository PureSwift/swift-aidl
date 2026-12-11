import AIDLCore
import AndroidFramework
import Binder
import Foundation
import Testing

/// AIDL's untyped `List`, as `Parcel.writeList` writes it.
@Suite struct ListTests {

    @Test func matchesWriteList() throws {
        var parcel = Parcel()
        try AndroidFramework.List([.string("a"), .int(2), .null]).write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(3))
        expected.append(Int32(0)); expected.append("a")  // VAL_STRING
        expected.append(Int32(1)); expected.append(Int32(2))  // VAL_INTEGER
        expected.append(Int32(-1))  // VAL_NULL
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try AndroidFramework.List(from: &reader) == [.string("a"), .int(2), .null])
        #expect(reader.isAtEnd)
    }

    @Test func nullIsMinusOne() throws {
        var parcel = Parcel()
        try AndroidFramework.List.write(nil, to: &parcel)
        #expect(parcel.bytes == [0xFF, 0xFF, 0xFF, 0xFF])
        var reader = parcel.reader()
        #expect(try AndroidFramework.List.read(from: &reader) == nil)
        reader = parcel.reader()
        #expect(throws: ParcelError.self) { try AndroidFramework.List(from: &reader) }
    }

    @Test func emptyIsZero() throws {
        var parcel = Parcel()
        try AndroidFramework.List().write(to: &parcel)
        #expect(parcel.bytes == [0, 0, 0, 0])
        var reader = parcel.reader()
        #expect(try AndroidFramework.List.read(from: &reader)?.isEmpty == true)
    }

    @Test func generatedBindingsUseUntypedList() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("demo/IListService.aidl")
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try """
            package demo;
            interface IListService {
                List echo(in List values);
                @nullable List find(String key);
                int count(in @nullable List values);
            }

            """.write(to: file, atomically: true, encoding: .utf8)
        let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("GeneratedListService.swift")
        #expect(try AIDLCompiler().compile(sourcePath: file.path, frameworkParcelables: true)
            == String(contentsOf: fixture, encoding: .utf8))
        #expect(throws: AIDLSwiftGenerationError.self) { try AIDLCompiler().compile(sourcePath: file.path) }

        let proxy = IListServiceProxy(remote: ListService())
        let values: AndroidFramework.List = [.string("value"), .long(7)]
        #expect(try await proxy.echo(values) == values)
        #expect(try await proxy.find("missing") == nil)
        #expect(try await proxy.find("key") == values)
        #expect(try await proxy.count(nil) == -1)
        #expect(try await proxy.count(values) == 2)
    }
}

private final class ListService: IListServiceStub, @unchecked Sendable {
    override func echo(_ values: AndroidFramework.List) async throws -> AndroidFramework.List { values }

    override func find(_ key: String) async throws -> AndroidFramework.List? {
        key == "key" ? [.string("value"), .long(7)] : nil
    }

    override func count(_ values: AndroidFramework.List?) async throws -> Int32 {
        values.map { Int32($0.values.count) } ?? -1
    }
}
