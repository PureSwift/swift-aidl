import AIDLCore
import AndroidFramework
import Binder
import Foundation
import SystemPackage
import Testing

/// `ParcelFileDescriptor` as Java's `writeToParcel` writes it, and as the
/// generator uses it for AIDL's built-in type.
@Suite struct ParcelFileDescriptorTests {

    /// Size of a `binder_fd_object`.
    private static let objectSize = 24

    @Test func matchesJavaLayout() throws {
        let (read, write) = try FileDescriptor.pipe()
        defer { try? read.close(); try? write.close() }

        var parcel = Parcel()
        parcel.append(Int32(7))
        try ParcelFileDescriptor(read).write(to: &parcel)
        // No comm channel, then one descriptor object recorded for the driver.
        #expect(parcel.count == 4 + 4 + Self.objectSize)
        #expect(parcel.objectOffsets == [8])
        var reader = parcel.reader()
        _ = try reader.readInt32()
        #expect(try reader.readInt32() == 0)

        var withChannel = Parcel()
        try ParcelFileDescriptor(read, communicationChannel: write).write(to: &withChannel)
        #expect(withChannel.count == 4 + 2 * Self.objectSize)
        #expect(withChannel.objectOffsets == [4, 4 + Self.objectSize])
        reader = withChannel.reader()
        #expect(try reader.readInt32() == 1)

        // In one process the reader gets the writer's own descriptors back.
        reader = withChannel.reader()
        let decoded = try ParcelFileDescriptor(from: &reader)
        #expect(decoded == ParcelFileDescriptor(read, communicationChannel: write))
        #expect(reader.isAtEnd)
    }

    @Test func rejectsAMissingDescriptor() {
        var parcel = Parcel()
        parcel.append(Int32(0))
        parcel.append(Int64(0))
        parcel.append(Int64(0))
        parcel.append(Int64(0))  // 24 bytes that are not a descriptor object
        var reader = parcel.reader()
        #expect(throws: ParcelError.self) { try ParcelFileDescriptor(from: &reader) }
    }

    @Test func generatedBindingsUseTheBuiltinType() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("demo/IFileService.aidl")
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try """
            package demo;
            interface IFileService {
                ParcelFileDescriptor open(String path);
                @nullable ParcelFileDescriptor find(String path);
                int count(in ParcelFileDescriptor[] descriptors);
            }

            """.write(to: file, atomically: true, encoding: .utf8)
        let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("GeneratedFileService.swift")
        #expect(try AIDLCompiler().compile(sourcePath: file.path, frameworkParcelables: true)
            == String(contentsOf: fixture, encoding: .utf8))
        #expect(throws: AIDLSwiftGenerationError.self) { try AIDLCompiler().compile(sourcePath: file.path) }

        let (read, write) = try FileDescriptor.pipe()
        defer { try? read.close(); try? write.close() }
        let proxy = IFileServiceProxy(remote: FileService(descriptor: read))
        #expect(try await proxy.open("/data") == ParcelFileDescriptor(read))
        #expect(try await proxy.find("/missing") == nil)
        #expect(try await proxy.count([ParcelFileDescriptor(read), ParcelFileDescriptor(write)]) == 2)
    }
}

private final class FileService: IFileServiceStub, @unchecked Sendable {
    let descriptor: FileDescriptor

    init(descriptor: FileDescriptor) {
        self.descriptor = descriptor
        super.init()
    }

    override func open(_ path: String) async throws -> ParcelFileDescriptor {
        ParcelFileDescriptor(descriptor)
    }

    override func find(_ path: String) async throws -> ParcelFileDescriptor? {
        nil
    }

    override func count(_ descriptors: [ParcelFileDescriptor]) async throws -> Int32 {
        Int32(descriptors.count)
    }
}
