@testable import AndroidFramework
import Binder
import Foundation
import SystemPackage
import Testing

/// `KeySet`, `Query`, `BluetoothHapPresetInfo`, `HubEndpointInfo`,
/// `AmbientContextEventRequest` and `DomainSet`, as their Java
/// `writeToParcel` writes them.
@Suite struct FrameworkParcelableBatchTests {

    /// Writes `value`, checks the bytes, and reads it back to the end.
    private func roundTrip<T: BinderParcelable & Equatable>(_ value: T, _ expected: Parcel) throws {
        var parcel = Parcel()
        try value.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try T(from: &reader) == value)
        #expect(reader.isAtEnd)
    }

    @Test func keySetMatchesJava() throws {
        let token = BinderStub(descriptor: "")
        var expected = Parcel()
        expected.appendStrongBinder(token)
        try roundTrip(KeySet(token: token), expected)
    }

    @Test func queryMatchesJava() throws {
        let extras = Bundle(["source": .string("launcher")])
        var expected = Parcel()
        expected.append("weather"); expected.append(Int64(123_456))
        try extras.write(to: &expected)
        try roundTrip(Query(input: "weather", timestampMillis: 123_456, extras: extras), expected)

        var noExtras = Parcel()
        noExtras.append("maps"); noExtras.append(Int64(1)); noExtras.append(Int32(-1))
        try roundTrip(Query(input: "maps", timestampMillis: 1), noExtras)
    }

    @Test func bluetoothHapPresetInfoMatchesJava() throws {
        var expected = Parcel()
        expected.append(Int32(3)); expected.append("Restaurant"); expected.append(true); expected.append(false)
        try roundTrip(BluetoothHapPresetInfo(index: 3, name: "Restaurant", isWritable: true, isAvailable: false), expected)
    }

    @Test func hubEndpointInfoMatchesJava() throws {
        let service = HubServiceInfo(serviceDescriptor: "android.hardware.IEcho", format: 1, majorVersion: 2, minorVersion: 1)
        let endpoint = HubEndpointInfo(
            hubId: 0x10, endpointId: 0x20, type: 2, name: "echo", version: 3, tag: nil,
            requiredPermissions: ["android.permission.ACCESS_CONTEXT_HUB"], services: [service]
        )
        var expected = Parcel()
        expected.append(Int64(0x10)); expected.append(Int64(0x20)); expected.append(Int32(2))
        expected.append("echo"); expected.append(Int32(3)); expected.appendNullString()
        expected.append(Int32(1)); expected.append("android.permission.ACCESS_CONTEXT_HUB")
        expected.append(Int32(1)); expected.append(Int32(1))  // one service, present
        expected.append("android.hardware.IEcho"); expected.append(Int32(1)); expected.append(Int32(2)); expected.append(Int32(1))
        try roundTrip(endpoint, expected)
    }

    @Test func ambientContextEventRequestMatchesJava() throws {
        let options = PersistableBundle(["sensitivity": .int(2)])
        var expected = Parcel()
        expected.append(Int32(2))
        for eventType: Int32 in [1, 2] { expected.append(Int32(1)); expected.append(eventType) }  // VAL_INTEGER
        expected.append(Int32(1))  // options present
        try options.write(to: &expected)
        try roundTrip(AmbientContextEventRequest(eventTypes: [2, 1], options: options), expected)
    }

    @Test func ambientContextEventRequestRejectsOtherValues() throws {
        var parcel = Parcel()
        parcel.append(Int32(1)); try Bundle.Value.string("cough").write(to: &parcel)
        var reader = parcel.reader()
        #expect(throws: AmbientContextEventRequestError.nonIntegerEventType) { try AmbientContextEventRequest(from: &reader) }
    }

    @Test func domainSetMatchesJava() throws {
        var expected = Parcel()
        expected.append(false)  // inline
        expected.append(Int32(2)); expected.append("a.example.com"); expected.append("b.example.com")
        try roundTrip(DomainSet(["b.example.com", "a.example.com"]), expected)
    }

    /// The `targetSizeExceeded` form: the set marshalled into its own parcel
    /// and sent as an in-place blob.
    @Test func domainSetReadsInPlaceBlob() throws {
        var set = Parcel()
        set.append(Int32(1)); set.append("example.com")
        var parcel = Parcel()
        parcel.append(true)
        parcel.append(Int32(set.bytes.count)); parcel.append(Int32(0))  // length, BLOB_INPLACE
        parcel.appendRaw(set.bytes)
        var reader = parcel.reader()
        #expect(try DomainSet(from: &reader) == DomainSet(["example.com"]))
        #expect(reader.isAtEnd)
    }

    /// The blob in shared memory, as Java sends it past 16 KB.
    @Test func domainSetReadsSharedMemoryBlob() throws {
        var set = Parcel()
        set.append(Int32(2)); set.append("example.com"); set.append("example.org")
        let path = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).path
        defer { try? FileManager.default.removeItem(atPath: path) }
        let file = try FileDescriptor.open(
            FilePath(path), .readWrite, options: [.create, .truncate], permissions: [.ownerReadWrite]
        )
        _ = try file.writeAll(set.bytes)
        var parcel = Parcel()
        parcel.append(true)
        parcel.append(Int32(set.bytes.count)); parcel.append(Int32(1))  // length, BLOB_ASHMEM_IMMUTABLE
        parcel.append(fileDescriptor: file)
        // In process the parcel holds this same descriptor; reading the blob
        // copies the memory and closes it.
        var reader = parcel.reader()
        #expect(try DomainSet(from: &reader) == DomainSet(["example.com", "example.org"]))
        #expect(reader.isAtEnd)
    }
}
