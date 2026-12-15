import Binder
import Testing
@testable import AndroidFramework

/// Companion device requests and the filters in them against their Java
/// `writeToParcel` layouts.
@Suite struct AssociationRequestTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on releases: [AndroidRelease] = [.android11, .android16],
        expected: (inout Parcel) throws -> Void
    ) throws {
        for release in releases {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expectedParcel = Parcel()
                try expected(&expectedParcel)
                var parcel = Parcel()
                try value.write(to: &parcel)
                #expect(parcel == expectedParcel, "\(T.self) on \(release)")
                var reader = parcel.reader()
                #expect(try T(from: &reader) == value, "\(T.self) on \(release)")
                #expect(reader.isAtEnd)
            }
        }
    }

    private static func ints(_ values: [Int32], to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static let uuid = ParcelUuid(mostSignificantBits: 1, leastSignificantBits: 2)
    private static let mask = ParcelUuid(mostSignificantBits: 3, leastSignificantBits: 4)
    private static let mac = MacAddress(rawValue: 0x0200_0000_0001)

    /// A marker, the length, then a byte array with its own.
    private static func bytes(_ values: [UInt8], to parcel: inout Parcel) {
        ints([1, Int32(values.count)], to: &parcel); parcel.append(bytes: values)
    }

    @Test func scanFilterAcrossReleases() throws {
        var filter = BluetoothLeScanFilter()
        filter.deviceName = "name"; filter.deviceAddress = "02:00:00:00:00:01"
        filter.serviceUuid = Self.uuid; filter.serviceUuidMask = Self.mask
        filter.serviceSolicitationUuid = Self.uuid
        filter.serviceDataUuid = Self.uuid; filter.serviceData = [1]; filter.serviceDataMask = [2]
        filter.manufacturerId = 5; filter.manufacturerData = [3]
        func appendHead(to parcel: inout Parcel) throws {
            func append(_ uuid: ParcelUuid, to parcel: inout Parcel) throws {
                parcel.append(Int32(1))
                if AndroidRelease.current < .android16 { parcel.append("android.os.ParcelUuid") }
                try uuid.write(to: &parcel)
            }
            parcel.append(Int32(1)); parcel.append("name"); parcel.append(Int32(1)); parcel.append("02:00:00:00:00:01")
            try append(Self.uuid, to: &parcel); try append(Self.mask, to: &parcel)
            try append(Self.uuid, to: &parcel); parcel.append(Int32(0))
            try append(Self.uuid, to: &parcel); Self.bytes([1], to: &parcel); Self.bytes([2], to: &parcel)
            parcel.append(Int32(5)); Self.bytes([3], to: &parcel); parcel.append(Int32(0))
        }
        try Self.check(filter, on: [.android11]) { try appendHead(to: &$0) }
        let irk = [UInt8](repeating: 7, count: 16)
        filter.addressType = 1; filter.irk = irk
        func append12(to parcel: inout Parcel) throws {
            try appendHead(to: &parcel); Self.ints([1, 1], to: &parcel); parcel.append(bytes: irk)
        }
        try Self.check(filter, on: [.android12]) { try append12(to: &$0) }
        filter.advertisingDataType = 6; filter.advertisingData = [8]; filter.advertisingDataMask = [9]
        func append13(to parcel: inout Parcel) throws {
            try append12(to: &parcel)
            parcel.append(Int32(6)); Self.bytes([8], to: &parcel); Self.bytes([9], to: &parcel)
        }
        try Self.check(filter, on: [.android13]) { try append13(to: &$0) }
        filter.transportBlockFilter = TransportBlockFilter(
            orgId: 1, tdsFlags: 2, tdsFlagsMask: 3, transportData: [4], transportDataMask: [5], wifiNanHash: [6]
        )
        try Self.check(filter, on: [.android14, .android15, .android16]) {
            try append13(to: &$0); Self.ints([1, 1, 1, 2, 3], to: &$0)
            for value in [4, 5, 6] as [UInt8] { Self.bytes([value], to: &$0) }
        }
    }

    @Test func emptyFilters() throws {
        try Self.check(BluetoothLeScanFilter(), on: [.android11]) { Self.ints([0, 0, 0, 0, 0, -1, 0], to: &$0) }
        try Self.check(BluetoothLeScanFilter(), on: [.android16]) {
            Self.ints([0, 0, 0, 0, 0, -1, 0, -1, 0, 0], to: &$0)
        }
        try Self.check(TransportBlockFilter(orgId: 1), on: [.android14]) { Self.ints([1, 0, 0, 0, 0], to: &$0) }
    }

    @Test func filterBytesMustHaveTheirLength() throws {
        var parcel = Parcel()
        Self.ints([1, 0, 0, 1, 2], to: &parcel); parcel.append(bytes: [1])
        var reader = parcel.reader()
        #expect(throws: ParcelError.invalidLength(2)) { try TransportBlockFilter(from: &reader) }
    }

    @Test func deviceFilters() throws {
        let bluetooth = BluetoothDeviceFilter(
            namePattern: "a.*", address: nil, serviceUuids: [Self.uuid], serviceUuidMasks: [nil]
        )
        try Self.check(bluetooth) {
            $0.append("a.*"); $0.appendNullString()
            $0.append(Int32(1)); $0.append("android.os.ParcelUuid"); try Self.uuid.write(to: &$0)
            $0.append(Int32(1)); $0.appendNullString()
        }
        var le = BluetoothLeDeviceFilter()
        le.namePattern = "b"; le.rawDataFilter = [1]; le.rawDataFilterMask = [2]
        le.renamePrefix = "<"; le.renameSuffix = ">"; le.renameBytesFrom = 3; le.renameBytesLength = 4
        le.renamesInReverseByteOrder = true
        try Self.check(le) {
            $0.append("b"); $0.append("android.bluetooth.le.ScanFilter"); try BluetoothLeScanFilter().write(to: &$0)
            $0.append(bytes: [1]); $0.append(bytes: [2]); $0.append("<"); $0.append(">")
            Self.ints([3, 4, -1, 0, 1], to: &$0)
        }
        try Self.check(WifiDeviceFilter(namePattern: "c", bssid: Self.mac, bssidMask: Self.mac)) {
            $0.append(Int32(3)); $0.append("c")
            for _ in 0 ..< 2 { $0.append(Int32(1)); try Self.mac.write(to: &$0) }
        }
        try Self.check(WifiDeviceFilter(bssidMask: Self.mac)) {
            $0.append(Int32(0)); $0.appendNullString(); $0.append(Int32(1)); try Self.mac.write(to: &$0)
        }
    }

    @Test func associationRequestAcrossReleases() throws {
        let wifi = WifiDeviceFilter(namePattern: "c", bssidMask: Self.mac)
        let bluetooth = BluetoothDeviceFilter(address: "02:00:00:00:00:01")
        let le = BluetoothLeDeviceFilter()
        func appendFilters(to parcel: inout Parcel) throws {
            parcel.append(Int32(3))
            parcel.append("android.companion.WifiDeviceFilter"); try wifi.write(to: &parcel)
            parcel.append("android.companion.BluetoothDeviceFilter"); try bluetooth.write(to: &parcel)
            parcel.append("android.companion.BluetoothLeDeviceFilter"); try le.write(to: &parcel)
        }
        var request = AssociationRequest()
        request.isSingleDevice = true
        request.deviceFilters = [.wifi(wifi), .bluetooth(bluetooth), .bluetoothLe(le)]
        try Self.check(request, on: [.android11]) { $0.append(Int32(1)); try appendFilters(to: &$0) }

        request.skipsPrompt = true
        request.deviceProfile = "watch"; request.packageName = "com.example"
        request.deviceProfilePrivilegesDescription = "can"; request.creationTime = 5
        try Self.check(request, on: [.android12]) {
            $0.append(Int32(0x5D)); try appendFilters(to: &$0)
            $0.append("watch"); $0.append("com.example"); $0.append("can"); $0.append(Int64(5))
        }

        request.isSelfManaged = true; request.forcesConfirmation = true
        request.displayName = "Watch"; request.userId = 10
        try Self.check(request, on: [.android13]) {
            $0.append(Int32(0x57D)); try appendFilters(to: &$0)
            $0.append("watch"); try $0.appendCharSequence("Watch"); $0.append("com.example"); $0.append(Int32(10))
            $0.append("can"); $0.append(Int64(5))
        }

        let device = AssociatedDevice.wifi(WifiScanResult(bssid: "02:00:00:00:00:01"))
        request.associatedDevice = device
        func append14(flags: Int32, to parcel: inout Parcel) throws {
            parcel.append(flags); try appendFilters(to: &parcel)
            parcel.append("watch"); try parcel.appendCharSequence("Watch")
            parcel.append(Int32(1)); try device.write(to: &parcel)
            parcel.append("com.example"); parcel.append(Int32(10)); parcel.appendString8("can"); parcel.append(Int64(5))
        }
        try Self.check(request, on: [.android14, .android15]) { try append14(flags: 0x1FF, to: &$0) }

        let icon = Icon(.uri("content://icon"))
        request.skipsRoleGrant = true; request.deviceIcon = icon
        try Self.check(request, on: [.android16]) {
            try append14(flags: 0x3FF, to: &$0); $0.append(Int32(1)); try icon.write(to: &$0)
        }
    }

    /// Each boolean has its own bit, which the all-set flags above cannot show.
    @Test func associationRequestFlagBits() throws {
        func bits(_ release: AndroidRelease, _ set: (inout AssociationRequest) -> Void) throws -> Int32 {
            var request = AssociationRequest()
            set(&request)
            return try AndroidRelease.$scoped.withValue(release) {
                var parcel = Parcel()
                try request.write(to: &parcel)
                var reader = parcel.reader()
                return try reader.readInt32()
            }
        }
        #expect(try bits(.android14) { $0.isSelfManaged = true } == 0x2)
        #expect(try bits(.android14) { $0.forcesConfirmation = true } == 0x4)
        #expect(try bits(.android14) { $0.skipsPrompt = true } == 0x8)
        #expect(try bits(.android14) { $0.deviceProfile = "" } == 0x10)
        #expect(try bits(.android14) { $0.displayName = "" } == 0x20)
        #expect(try bits(.android14) { $0.packageName = "" } == 0x80)
        #expect(try bits(.android14) { $0.deviceProfilePrivilegesDescription = "" } == 0x100)
        #expect(try bits(.android15) { $0.skipsRoleGrant = true } == 0)
        #expect(try bits(.android16) { $0.skipsRoleGrant = true } == 0x200)
        #expect(try bits(.android13) { $0.isSelfManaged = true } == 0x10)
        #expect(try bits(.android13) { $0.forcesConfirmation = true } == 0x20)
        #expect(try bits(.android13) { $0.skipsPrompt = true } == 0x400)
        #expect(try bits(.android13) { $0.deviceProfile = "" } == 0x4)
        #expect(try bits(.android13) { $0.displayName = "" } == 0x8)
        #expect(try bits(.android13) { $0.packageName = "" } == 0x40)
        #expect(try bits(.android12) { $0.skipsPrompt = true } == 0x40)
        #expect(try bits(.android12) { $0.packageName = "" } == 0x8)
        #expect(try bits(.android11) { $0.skipsPrompt = true } == 0)
    }
}
