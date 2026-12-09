import AIDLCore
import AndroidFramework
import Binder
import Foundation
import Synchronization
import Testing

// MARK: - Layouts

/// Each type writes exactly what its Java `writeToParcel` writes.
@Test func frameworkParcelablesMatchJavaLayouts() throws {
    var expected = Parcel()
    expected.append("00:11:22:AA:BB:CC")
    expected.append(Int32(1))
    try expectLayout(BluetoothDevice(address: "00:11:22:AA:BB:CC", addressType: .random), expected)

    expected = Parcel()
    expected.append("com.example")
    expected.append("com.example.Service")
    try expectLayout(ComponentName(packageName: "com.example", className: "com.example.Service"), expected)

    expected = Parcel()
    expected.append(Int64(0x123E_4567_E89B_12D3))
    expected.append(Int64(bitPattern: 0xA456_4266_1417_4000))
    try expectLayout(ParcelUuid(UUID(uuidString: "123e4567-e89b-12d3-a456-426614174000")!), expected)

    expected = Parcel()
    expected.append(Int32(10))
    try expectLayout(UserHandle(identifier: 10), expected)

    expected = Parcel()
    expected.append("someone@example.com")
    expected.append("com.example")
    expected.appendNullString()
    try expectLayout(Account(name: "someone@example.com", type: "com.example"), expected)

    expected = Parcel()
    expected.append("someone@example.com")
    expected.append("com.example")
    expected.append("access")
    try expectLayout(Account(name: "someone@example.com", type: "com.example", accessID: "access"), expected)
}

private func expectLayout<Value: BinderParcelable & Equatable>(_ value: Value, _ expected: Parcel) throws {
    var parcel = Parcel()
    try value.write(to: &parcel)
    #expect(parcel.bytes == expected.bytes, "\(Value.self) layout")
    var reader = parcel.reader()
    #expect(try Value(from: &reader) == value)
    #expect(reader.isAtEnd)
}

@Test func parcelUuidBridgesFoundationUUID() {
    let uuid = UUID()
    #expect(ParcelUuid(uuid).uuid == uuid)
    let fixed = try! #require(UUID(uuidString: "00000000-0000-0000-8000-000000000001"))
    #expect(ParcelUuid(fixed) == ParcelUuid(mostSignificantBits: 0, leastSignificantBits: Int64.min + 1))
}

@Test func frameworkParcelablesRejectWhatJavaRejects() {
    var nullAddress = Parcel()
    nullAddress.appendNullString()
    nullAddress.append(Int32(0))
    #expect(throws: ParcelError.invalidLength(-1)) { try decode(BluetoothDevice.self, nullAddress) }

    var nullClass = Parcel()
    nullClass.append("com.example")
    nullClass.appendNullString()
    #expect(throws: ParcelError.invalidLength(-1)) { try decode(ComponentName.self, nullClass) }

    var emptyName = Parcel()
    emptyName.append("")
    emptyName.append("com.example")
    emptyName.appendNullString()
    #expect(throws: ParcelError.invalidLength(-1)) { try decode(Account.self, emptyName) }
}

@Test func unknownAddressTypesAreKept() throws {
    var parcel = Parcel()
    parcel.append("00:11:22:AA:BB:CC")
    parcel.append(Int32(7))
    #expect(try decode(BluetoothDevice.self, parcel).addressType.rawValue == 7)
}

private func decode<Value: BinderParcelable>(_ type: Value.Type, _ parcel: Parcel) throws -> Value {
    var reader = parcel.reader()
    return try Value(from: &reader)
}

/// The catalog the generator registers and the types the library provides
/// stay in step.
@Test func frameworkCatalogMatchesLibrary() {
    let implemented: [String: any BinderParcelable.Type] = [
        "android.accounts.Account": Account.self,
        "android.bluetooth.BluetoothDevice": BluetoothDevice.self,
        "android.content.ComponentName": ComponentName.self,
        "android.os.ParcelUuid": ParcelUuid.self,
        "android.os.UserHandle": UserHandle.self,
    ]
    #expect(Set(implemented.keys) == AIDLFrameworkParcelables.qualifiedNames)
    for (qualifiedName, type) in implemented {
        #expect(qualifiedName.hasSuffix("." + String(describing: type)))
    }
    #expect(AIDLFrameworkParcelables.module == "AndroidFramework")
}

// MARK: - Generated bindings

@Test func generatedBindingsUseFrameworkParcelables() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    defer { try? FileManager.default.removeItem(at: root) }
    for (path, source) in [
        ("android/bluetooth/BluetoothDevice.aidl", "package android.bluetooth; parcelable BluetoothDevice;"),
        ("android/content/ComponentName.aidl", "package android.content; parcelable ComponentName;"),
        ("demo/IDeviceManager.aidl", """
            package demo;
            import android.bluetooth.BluetoothDevice;
            import android.content.ComponentName;
            interface IDeviceManager {
                boolean connect(in BluetoothDevice device);
                @nullable ComponentName owner(in BluetoothDevice device);
                List<BluetoothDevice> bonded();
            }

            """),
    ] {
        let file = root.appendingPathComponent(path)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try source.write(to: file, atomically: true, encoding: .utf8)
    }
    let source = root.appendingPathComponent("demo/IDeviceManager.aidl").path
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("GeneratedDeviceManager.swift")
    #expect(try AIDLCompiler().compile(sourcePath: source, includePaths: [root.path], frameworkParcelables: true)
        == String(contentsOf: fixture, encoding: .utf8))
    #expect(throws: AIDLSwiftGenerationError.self) {
        try AIDLCompiler().compile(sourcePath: source, includePaths: [root.path])
    }

    let service = DeviceManagerService()
    let proxy = IDeviceManagerProxy(remote: service)
    let headset = BluetoothDevice(address: "00:11:22:AA:BB:CC")
    #expect(try await proxy.connect(headset))
    #expect(try await proxy.owner(headset) == ComponentName(packageName: "com.example", className: "com.example.Headset"))
    #expect(try await proxy.owner(BluetoothDevice(address: "FF:FF:FF:FF:FF:FF")) == nil)
    #expect(try await proxy.bonded() == [headset])

    // The device travels as a typed object: presence marker, then its fields.
    var request = Parcel()
    request.appendInterfaceToken(IDeviceManagerProxy.descriptor)
    request.append(Int32(1))
    try headset.write(to: &request)
    let reply = try await service.transact(code: IDeviceManagerTransactionCode.connect, data: request, flags: [])
    var reader = reply.reader()
    try reader.readException()
    #expect(try reader.readBool())
}

private final class DeviceManagerService: IDeviceManagerStub, @unchecked Sendable {
    let connected = Mutex<[BluetoothDevice]>([])

    override func connect(_ device: BluetoothDevice) async throws -> Bool {
        connected.withLock { $0.append(device) }
        return true
    }

    override func owner(_ device: BluetoothDevice) async throws -> ComponentName? {
        connected.withLock { $0.contains(device) }
            ? ComponentName(packageName: "com.example", className: "com.example.Headset") : nil
    }

    override func bonded() async throws -> [BluetoothDevice] {
        connected.withLock { $0 }
    }
}
