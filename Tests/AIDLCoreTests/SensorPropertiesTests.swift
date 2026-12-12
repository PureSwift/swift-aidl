@testable import AndroidFramework
import Binder
import Testing

/// `SensorPropertiesInternal`, `ComponentInfoInternal` and the display `Time`,
/// as their Java `writeToParcel` writes them.
@Suite struct SensorPropertiesTests {

    private static let component = ComponentInfoInternal(
        componentId: "matcher", hardwareVersion: "1", firmwareVersion: nil, serialNumber: "S", softwareVersion: "2"
    )

    private static func appendComponentBody(to p: inout Parcel) {
        p.append("android.hardware.biometrics.ComponentInfoInternal")
        p.append("matcher"); p.append("1"); p.appendNullString(); p.append("S"); p.append("2")
    }

    @Test(arguments: AndroidRelease.allCases.filter { $0 >= .android12 })
    func matchesJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            let properties = SensorPropertiesInternal(
                sensorId: 4, sensorStrength: 2, maxEnrollmentsPerUser: 5, componentInfo: [Self.component],
                resetLockoutRequiresHardwareAuthToken: true
            )
            var expected = Parcel()
            expected.append(Int32(4)); expected.append(Int32(2)); expected.append(Int32(5))
            expected.append(Int32(1))  // one component
            expected.append(Int32(4))  // VAL_PARCELABLE
            var body = Parcel()
            Self.appendComponentBody(to: &body)
            if release >= .android13 { expected.append(Int32(body.bytes.count)) }  // length, from Android 13
            expected.appendRaw(body.bytes)
            expected.append(true); expected.append(false)

            var parcel = Parcel()
            try properties.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
            var reader = parcel.reader()
            #expect(try SensorPropertiesInternal(from: &reader) == properties)
            #expect(reader.isAtEnd)
        }
    }

    @Test(arguments: [AndroidRelease.android12, .android16])
    func listDropsNullsAndRejectsOtherValues(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in
            var parcel = Parcel()
            parcel.append(Int32(2))
            parcel.append(Int32(-1))  // VAL_NULL
            parcel.append(Int32(4))
            var body = Parcel()
            Self.appendComponentBody(to: &body)
            if release >= .android13 { parcel.append(Int32(body.bytes.count)) }
            parcel.appendRaw(body.bytes)
            var reader = parcel.reader()
            #expect(try reader.readParcelableList(ComponentInfoInternal.self) == [Self.component])

            parcel = Parcel()
            parcel.append(Int32(1))
            parcel.append(Int32(0)); parcel.append("not a parcelable")  // VAL_STRING
            reader = parcel.reader()
            #expect(throws: ParcelableClassError.self) { try reader.readParcelableList(ComponentInfoInternal.self) }
        }
    }

    @Test func timeMatchesJava() throws {
        let time = Time(hour: 22, minute: 30, second: 5, nanosecond: 7)
        var expected = Parcel()
        for value: Int32 in [22, 30, 5, 7] { expected.append(value) }
        var parcel = Parcel()
        try time.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try Time(from: &reader) == time)
        #expect(reader.isAtEnd)
    }
}
