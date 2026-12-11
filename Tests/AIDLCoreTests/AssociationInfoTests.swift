@testable import AndroidFramework
import Binder
import Testing

/// `AssociationInfo` and the types inside it, as their Java `writeToParcel`
/// writes them.
@Suite struct AssociationInfoTests {

    private static let releases = AndroidRelease.allCases.filter { $0 >= .android13 }
    private static let mac = MacAddress(rawValue: 0x0011_2233_4455)
    private static let device = BluetoothDevice(address: "00:11:22:33:44:55")
    private static let icon = Icon(.uri("content://icon"))

    private static func association(_ release: AndroidRelease) -> AssociationInfo {
        var info = AssociationInfo(id: 12, userId: 10, packageName: "com.example.watch")
        info.deviceMacAddress = mac
        info.displayName = "Watch"
        info.deviceProfile = "android.app.role.COMPANION_DEVICE_WATCH"
        info.isSelfManaged = true
        info.timeApprovedMs = 1_700_000_000_000
        if release >= .android14 {
            info.associatedDevice = .bluetooth(device)
            info.isRevoked = true
            info.systemDataSyncFlags = 1
        }
        if release == .android15 { info.tag = "primary" }
        if release >= .android15 { info.isPending = true }
        if release >= .android16 {
            info.deviceIcon = icon
            info.deviceId = DeviceId(customId: "watch-1", macAddress: mac)
        }
        return info
    }

    @Test(arguments: releases)
    func matchesJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var e = Parcel()
            e.append(Int32(12)); e.append(Int32(10)); e.append("com.example.watch")
            if release == .android15 { e.append("primary") }
            e.append(Int32(1)); e.append(Int64(0x0011_2233_4455))  // MAC, typed
            e.append(Int32(1)); e.appendString8("Watch")  // CharSequence
            e.append("android.app.role.COMPANION_DEVICE_WATCH")
            if release >= .android14 {
                e.append(Int32(1)); e.append(Int32(0))  // present, classic Bluetooth
                e.append("00:11:22:33:44:55"); e.append(Int32(0))
            }
            e.append(true); e.append(false)  // self-managed, notify nearby
            if release >= .android14 { e.append(true) }  // revoked
            if release >= .android15 { e.append(true) }  // pending
            e.append(Int64(1_700_000_000_000)); e.append(Int64.max)
            if release >= .android14 { e.append(Int32(1)) }
            if release >= .android16 {
                e.append(Int32(1)); try Self.icon.write(to: &e)
                e.append(Int32(1)); e.append(Int32(1))  // both device ID markers
                e.append(Int32(1)); e.appendString8("watch-1")
                e.append(Int32(1)); e.append(Int64(0x0011_2233_4455))
            }

            let info = Self.association(release)
            var parcel = Parcel()
            try info.write(to: &parcel)
            #expect(parcel.bytes == e.bytes)
            var reader = parcel.reader()
            #expect(try AssociationInfo(from: &reader) == info)
            #expect(reader.isAtEnd)
        }
    }

    @Test func android16WithoutIconOrDeviceId() throws {
        try AndroidRelease.$scoped.withValue(.android16) {
            let info = AssociationInfo(id: 1, userId: 0, packageName: nil)
            var parcel = Parcel()
            try info.write(to: &parcel)
            var e = Parcel()
            e.append(Int32(1)); e.append(Int32(0)); e.appendNullString()
            e.append(Int32(0))  // no MAC
            e.append(Int32(1)); e.appendString8(nil)  // null CharSequence
            e.appendNullString()
            e.append(Int32(0))  // no associated device
            for _ in 0 ..< 4 { e.append(false) }
            e.append(Int64(0)); e.append(Int64.max); e.append(Int32(0))
            e.append(Int32(0)); e.append(Int32(0))
            #expect(parcel.bytes == e.bytes)
            var reader = parcel.reader()
            #expect(try AssociationInfo(from: &reader) == info)
        }
    }

    @Test func associatedDeviceKinds() throws {
        let wifi = AssociatedDevice.wifi(WifiScanResult())
        var parcel = Parcel()
        try wifi.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try reader.readInt32() == 2)
        reader = parcel.reader()
        #expect(try AssociatedDevice(from: &reader) == wifi)

        parcel = Parcel()
        parcel.append(Int32(7))
        reader = parcel.reader()
        #expect(throws: AssociatedDeviceError.unknownType(7)) { try AssociatedDevice(from: &reader) }
    }

    @Test func deviceIdWithoutCustomId() throws {
        let id = DeviceId(macAddress: nil)
        var parcel = Parcel()
        try id.write(to: &parcel)
        var e = Parcel()
        e.append(Int32(0)); e.append(Int32(0))
        #expect(parcel.bytes == e.bytes)
        var reader = parcel.reader()
        #expect(try DeviceId(from: &reader) == id)
    }
}
