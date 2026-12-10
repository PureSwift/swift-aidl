@testable import AndroidFramework
import Binder
import Testing

/// `SearchSessionId`, `SmartspaceSessionId`, `UsbAccessory` and `UserInfo`,
/// as their Java `writeToParcel` writes them.
@Suite struct SessionAndDeviceTests {

    private func expectLayout<Value: BinderParcelable & Equatable>(_ value: Value, _ expected: Parcel) throws {
        var parcel = Parcel()
        try value.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try Value(from: &reader) == value)
        #expect(reader.isAtEnd)
    }

    @Test func searchSessionId() throws {
        var expected = Parcel()
        expected.append("search")
        expected.append(Int32(10))
        try expectLayout(SearchSessionId(id: "search", userId: 10), expected)
    }

    @Test func smartspaceSessionId() throws {
        var expected = Parcel()
        expected.append("smartspace")
        expected.append(Int32(1))
        expected.append(Int32(0))  // UserHandle.SYSTEM
        try expectLayout(SmartspaceSessionId(id: "smartspace", userHandle: UserHandle(identifier: 0)), expected)

        var empty = Parcel()
        empty.appendNullString()
        empty.append(Int32(0))
        try expectLayout(SmartspaceSessionId(id: nil, userHandle: nil), empty)
    }

    @Test func usbAccessory() throws {
        let reader = BinderStub(descriptor: "android.hardware.usb.IUsbSerialReader")
        let accessory = UsbAccessory(
            manufacturer: "Example", model: "Dock", description: nil, version: "1.0",
            uri: "https://example.com", serialNumberReader: reader
        )
        var expected = Parcel()
        expected.append("Example")
        expected.append("Dock")
        expected.appendNullString()
        expected.append("1.0")
        expected.append("https://example.com")
        expected.appendStrongBinder(reader)
        try expectLayout(accessory, expected)
    }

    @Test func userInfo() throws {
        var user = UserInfo(id: 10, name: "Work", flags: 0x1030)
        user.userType = "android.os.usertype.profile.MANAGED"
        user.serialNumber = 11
        user.creationTime = 1_700_000_000_000
        user.profileGroupId = 0
        user.profileBadge = 1
        var expected = Parcel()
        expected.append(Int32(10))
        expected.appendString8("Work")
        expected.appendString8(nil)  // iconPath
        expected.append(Int32(0x1030))
        expected.appendString8("android.os.usertype.profile.MANAGED")
        expected.append(Int32(11))
        expected.append(Int64(1_700_000_000_000))
        expected.append(Int64(0))  // lastLoggedInTime
        expected.appendString8(nil)  // lastLoggedInFingerprint
        expected.append(Int32(0))  // partial
        expected.append(Int32(0))  // preCreated
        expected.append(Int32(0))  // profileGroupId
        expected.append(Int32(0))  // guestToRemove
        expected.append(Int32(-10000))  // restrictedProfileParentId
        expected.append(Int32(1))  // profileBadge
        try expectLayout(user, expected)
    }
}
