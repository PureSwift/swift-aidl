import Binder
import Testing
@testable import AndroidFramework

/// `GetCredentialRequest`, `AdvertiseData` and `BluetoothGattService`
/// against their Java `writeToParcel` layouts.
@Suite struct CredentialAdvertiseGattTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on release: AndroidRelease, expected: (inout Parcel) throws -> Void
    ) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in
            var expectedParcel = Parcel()
            try expected(&expectedParcel)
            var parcel = Parcel()
            try value.write(to: &parcel)
            #expect(parcel.bytes == expectedParcel.bytes, "\(T.self) on \(release)")
            var reader = parcel.reader()
            #expect(try T(from: &reader) == value, "\(T.self) on \(release)")
            #expect(reader.isAtEnd)
        }
    }

    private static let heartRate = ParcelUuid(mostSignificantBits: 0x0000_180D_0000_1000, leastSignificantBits: -0x7FFF_FF7F_A064_CB05)
    private static let measurement = ParcelUuid(mostSignificantBits: 0x0000_2A37_0000_1000, leastSignificantBits: -0x7FFF_FF7F_A064_CB05)
    private static let clientConfig = ParcelUuid(mostSignificantBits: 0x0000_2902_0000_1000, leastSignificantBits: -0x7FFF_FF7F_A064_CB05)

    @Test func getCredentialRequest() throws {
        let provider = ComponentName(packageName: "com.example.passwords", className: "com.example.passwords.Service")
        let option = CredentialOption(
            type: "android.credentials.TYPE_PASSWORD_CREDENTIAL", credentialRetrievalData: Bundle(["id": .string("a")]),
            isSystemProviderRequired: true, allowedProviders: [provider]
        )
        let request = GetCredentialRequest(credentialOptions: [option], origin: "https://example.com")
        try Self.check(request, on: .android14) {
            $0.append(Int32(1)); $0.append(Int32(1))
            $0.appendString8("android.credentials.TYPE_PASSWORD_CREDENTIAL")
            try $0.appendBundle(Bundle(["id": .string("a")])); try $0.appendBundle(Bundle())
            $0.append(true); try $0.appendParcelableList([provider])
            try $0.appendBundle(Bundle()); $0.append(true); $0.appendString8("https://example.com")
        }
    }

    @Test func advertiseDataAcrossReleases() throws {
        var data = AdvertiseData(
            serviceUuids: [Self.heartRate], manufacturerSpecificData: [0x00E0: [1, 2], 0x004C: [3]],
            serviceData: [.init(uuid: Self.heartRate, data: [9])], includeDeviceName: true
        )
        func head(_ parcel: inout Parcel) throws {
            parcel.append(Int32(1)); parcel.append(Int32(1)); try Self.heartRate.write(to: &parcel)
        }
        func tail(_ parcel: inout Parcel) throws {
            parcel.append(Int32(2))
            parcel.append(Int32(0x004C)); parcel.append(bytes: [3])
            parcel.append(Int32(0x00E0)); parcel.append(bytes: [1, 2])
            parcel.append(Int32(1)); try parcel.appendPresent(Self.heartRate); parcel.append(bytes: [9])
            parcel.append(Int32(0)); parcel.append(Int32(1))
        }
        try Self.check(data, on: .android11) { try head(&$0); try tail(&$0) }
        data.serviceSolicitationUuids = [Self.measurement]
        try Self.check(data, on: .android12) {
            try head(&$0); $0.append(Int32(1)); $0.append(Int32(1)); try Self.measurement.write(to: &$0)
            try tail(&$0)
        }
        data.transportDiscoveryData = [
            TransportDiscoveryData(transportBlocks: [
                TransportBlock(orgId: 1, tdsFlags: 2, transportData: [7, 8]), TransportBlock(orgId: 2, tdsFlags: 0),
            ])
        ]
        try Self.check(data, on: .android13) {
            try head(&$0); $0.append(Int32(1)); $0.append(Int32(1)); try Self.measurement.write(to: &$0)
            $0.append(Int32(1)); $0.append(Int32(1)); $0.append(Int32(1))
            $0.append(Int32(2))
            $0.append(Int32(1)); for value: Int32 in [1, 2, 2] { $0.append(value) }; $0.append(bytes: [7, 8])
            $0.append(Int32(1)); for value: Int32 in [2, 0, 0] { $0.append(value) }
            try tail(&$0)
        }
    }

    @Test func bluetoothGattServiceWritesUuidsInlineFromAndroid16() throws {
        let service = BluetoothGattService(
            uuid: Self.heartRate, instanceId: 40,
            characteristics: [
                BluetoothGattCharacteristic(
                    uuid: Self.measurement, instance: 42, properties: 0x10, permissions: 0,
                    descriptors: [BluetoothGattDescriptor(uuid: Self.clientConfig, instance: 44, permissions: 0x11)]
                )
            ],
            includedServices: [BluetoothGattIncludedService(uuid: Self.clientConfig, instanceId: 50, serviceType: 1)]
        )
        func body(_ parcel: inout Parcel, uuid: (inout Parcel, ParcelUuid) throws -> Void) throws {
            try uuid(&parcel, Self.heartRate); parcel.append(Int32(40)); parcel.append(Int32(0))
            parcel.append(Int32(1)); parcel.append(Int32(1))
            try uuid(&parcel, Self.measurement)
            for value: Int32 in [42, 0x10, 0, 16, 2] { parcel.append(value) }
            parcel.append(Int32(1)); parcel.append(Int32(1))
            try uuid(&parcel, Self.clientConfig); parcel.append(Int32(44)); parcel.append(Int32(0x11))
            parcel.append(Int32(1)); parcel.append(Int32(1))
            try uuid(&parcel, Self.clientConfig); parcel.append(Int32(50)); parcel.append(Int32(1))
        }
        try Self.check(service, on: .android15) { try body(&$0) { try $0.appendParcelable($1) } }
        try Self.check(service, on: .android16) { try body(&$0) { try $1.write(to: &$0) } }
    }
}
