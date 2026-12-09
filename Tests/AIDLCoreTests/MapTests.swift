import AIDLCore
import AndroidFramework
import Binder
import Foundation
import Testing

/// AIDL's untyped `Map`, as `Parcel.writeMap` writes it.
@Suite struct MapTests {

    @Test func matchesWriteMap() throws {
        var parcel = Parcel()
        try AndroidFramework.Map(["b": .int(2), "a": .string("x")]).write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(2))
        expected.append(Int32(0)); expected.append("a")  // VAL_STRING key
        expected.append(Int32(0)); expected.append("x")  // VAL_STRING value
        expected.append(Int32(0)); expected.append("b")
        expected.append(Int32(1)); expected.append(Int32(2))  // VAL_INTEGER
        #expect(parcel.bytes == expected.bytes)
    }

    @Test func nullIsMinusOne() throws {
        var parcel = Parcel()
        try AndroidFramework.Map.write(nil, to: &parcel)
        #expect(parcel.bytes == [0xFF, 0xFF, 0xFF, 0xFF])
        var reader = parcel.reader()
        #expect(try AndroidFramework.Map.read(from: &reader) == nil)
        reader = parcel.reader()
        #expect(throws: ParcelError.self) { try AndroidFramework.Map(from: &reader) }
    }

    @Test func keepsNonStringKeysInOrder() throws {
        let map = AndroidFramework.Map([
            .init(key: .int(7), value: .bool(true)),
            .init(key: .null, value: .long(1)),
            .init(key: .string("k"), value: .bundle(AndroidFramework.Bundle(["n": .int(1)]))),
        ])
        var parcel = Parcel()
        try map.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try AndroidFramework.Map(from: &reader) == map)
        #expect(reader.isAtEnd)
    }

    @Test func subscriptEditsStringKeys() {
        var map = AndroidFramework.Map(["a": .int(1)])
        map["b"] = .int(2)
        map["a"] = .int(3)
        #expect(map.entries.map(\.value) == [.int(3), .int(2)])
        map["a"] = nil
        #expect(map["a"] == nil)
        #expect(map["b"] == .int(2))
    }

    @Test func generatedBindingsUseUntypedMap() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("demo/IMapService.aidl")
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try """
            package demo;
            interface IMapService {
                Map echo(in Map values);
                @nullable Map find(String key);
                int count(in @nullable Map values);
            }

            """.write(to: file, atomically: true, encoding: .utf8)
        let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("GeneratedMapService.swift")
        #expect(try AIDLCompiler().compile(sourcePath: file.path, frameworkParcelables: true)
            == String(contentsOf: fixture, encoding: .utf8))
        #expect(throws: AIDLSwiftGenerationError.self) { try AIDLCompiler().compile(sourcePath: file.path) }

        let proxy = IMapServiceProxy(remote: MapService())
        let values = AndroidFramework.Map(["key": .string("value")])
        #expect(try await proxy.echo(values) == values)
        #expect(try await proxy.find("missing") == nil)
        #expect(try await proxy.find("key") == values)
        #expect(try await proxy.count(nil) == -1)
        #expect(try await proxy.count(values) == 1)
    }
}

private final class MapService: IMapServiceStub, @unchecked Sendable {
    override func echo(_ values: AndroidFramework.Map) async throws -> AndroidFramework.Map { values }

    override func find(_ key: String) async throws -> AndroidFramework.Map? {
        key == "key" ? AndroidFramework.Map(["key": .string("value")]) : nil
    }

    override func count(_ values: AndroidFramework.Map?) async throws -> Int32 {
        values.map { Int32($0.entries.count) } ?? -1
    }
}
