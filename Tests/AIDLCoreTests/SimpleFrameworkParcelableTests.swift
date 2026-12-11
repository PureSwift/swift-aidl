@testable import AndroidFramework
import Binder
import Testing

/// `RectF`, `VersionedPackage`, `TextClassificationSessionId` and `WifiSsid`,
/// as their Java `writeToParcel` writes them.
@Suite struct SimpleFrameworkParcelableTests {

    @Test func rectFMatchesJava() throws {
        let rect = RectF(left: 1.5, top: -2, right: 10.25, bottom: 20)
        var parcel = Parcel()
        try rect.write(to: &parcel)
        var expected = Parcel()
        for value: Float in [1.5, -2, 10.25, 20] { expected.append(bitPattern: value.bitPattern) }
        #expect(parcel.bytes == expected.bytes)
        #expect(rect.width == 8.75 && rect.height == 22)

        var reader = parcel.reader()
        #expect(try RectF(from: &reader) == rect)
        #expect(reader.isAtEnd)
    }

    @Test func versionedPackageMatchesJava() throws {
        let package = VersionedPackage(packageName: "com.example.app", versionCode: 0x1_0000_0002)
        var parcel = Parcel()
        try package.write(to: &parcel)
        var expected = Parcel()
        expected.appendString8("com.example.app")
        expected.append(Int64(0x1_0000_0002))
        #expect(parcel.bytes == expected.bytes)

        var reader = parcel.reader()
        #expect(try VersionedPackage(from: &reader) == package)
        #expect(reader.isAtEnd)
    }

    @Test func textClassificationSessionIdMatchesJava() throws {
        let token = BinderStub(descriptor: "android.os.Binder")
        let session = TextClassificationSessionId(value: "session-1", token: token)
        var parcel = Parcel()
        try session.write(to: &parcel)
        var expected = Parcel()
        expected.append("session-1")
        expected.appendStrongBinder(token)
        #expect(parcel.bytes == expected.bytes)

        var reader = parcel.reader()
        #expect(try TextClassificationSessionId(from: &reader) == session)
        #expect(reader.isAtEnd)
    }

    @Test func textClassificationSessionIdWithoutToken() throws {
        var parcel = Parcel()
        try TextClassificationSessionId(value: "session-2").write(to: &parcel)
        var reader = parcel.reader()
        let read = try TextClassificationSessionId(from: &reader)
        #expect(read.value == "session-2" && read.token == nil)
        #expect(reader.isAtEnd)
    }

    @Test(arguments: AndroidRelease.allCases)
    func wifiSsidMatchesJava(release: AndroidRelease) throws {
        let ssid = WifiSsid("Home")
        var expected = Parcel()
        if release < .android13 { expected.append(Int32(4)) }  // octets.size()
        expected.append(Int32(4))  // byte array length
        expected.appendRaw(Array("Home".utf8))

        try AndroidRelease.$scoped.withValue(release) {
            var parcel = Parcel()
            try ssid.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)

            var reader = parcel.reader()
            let read = try WifiSsid(from: &reader)
            #expect(read == ssid && read.text == "Home")
            #expect(reader.isAtEnd)
        }
    }

    @Test func wifiSsidRejectsMismatchedLengthOnAndroid11() throws {
        var parcel = Parcel()
        parcel.append(Int32(3))
        parcel.append(bytes: Array("Home".utf8))
        try AndroidRelease.$scoped.withValue(.android11) {
            var reader = parcel.reader()
            #expect(throws: ParcelError.self) { try WifiSsid(from: &reader) }
        }
    }
}
