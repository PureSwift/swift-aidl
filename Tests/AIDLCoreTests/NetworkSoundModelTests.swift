import Binder
import Testing
@testable import AndroidFramework

/// `Network` and `SoundTrigger.GenericSoundModel` against their Java
/// `writeToParcel` layouts.
@Suite struct NetworkSoundModelTests {

    @Test func networkIsItsNetId() throws {
        var parcel = Parcel()
        try Network(netId: 100).write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(100))
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try Network(from: &reader) == Network(netId: 100))
        #expect(reader.isAtEnd)
    }

    private static let uuid = ParcelUuid(
        mostSignificantBits: Int64(bitPattern: 0x0123_4567_89AB_CDEF), leastSignificantBits: Int64(bitPattern: 0xFEDC_BA98_7654_3210)
    )

    @Test func formatsUUIDsAsJavaDoes() throws {
        #expect(Self.uuid.javaString == "01234567-89ab-cdef-fedc-ba9876543210")
        #expect(try ParcelUuid(javaString: "01234567-89AB-cdef-fedc-ba9876543210") == Self.uuid)
        // Java accepts groups narrower than their place.
        #expect(try ParcelUuid(javaString: "1-2-3-4-5") == ParcelUuid(
            mostSignificantBits: 0x0000_0001_0002_0003, leastSignificantBits: 0x0004_0000_0000_0005
        ))
        for invalid in ["", "1-2-3-4", "1-2-3-4-5-6", "123456789-0-0-0-0", "g-0-0-0-0", "1--3-4-5"] {
            #expect(throws: SoundTriggerError.invalidUUID(invalid)) { try ParcelUuid(javaString: invalid) }
        }
    }

    @Test func genericSoundModelMatchesItsJavaLayout() throws {
        let vendor = ParcelUuid(mostSignificantBits: 1, leastSignificantBits: 2)
        let model = SoundTrigger.GenericSoundModel(uuid: Self.uuid, vendorUuid: vendor, data: [1, 2, 3, 4, 5], version: 3)
        var expected = Parcel()
        expected.append("01234567-89ab-cdef-fedc-ba9876543210")
        expected.append(Int32(36))
        expected.append("00000000-0000-0001-0000-000000000002")
        expected.append(Int32(5))
        expected.append(Int32(0))  // in place
        expected.appendRaw([1, 2, 3, 4, 5])
        expected.append(Int32(3))
        var parcel = Parcel()
        try model.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try SoundTrigger.GenericSoundModel(from: &reader) == model)
        #expect(reader.isAtEnd)
    }

    @Test func genericSoundModelWithoutAVendor() throws {
        let model = SoundTrigger.GenericSoundModel(uuid: Self.uuid, data: [], version: -1)
        var parcel = Parcel()
        try model.write(to: &parcel)
        var expected = Parcel()
        expected.append("01234567-89ab-cdef-fedc-ba9876543210")
        expected.append(Int32(-1))
        expected.append(Int32(0))
        expected.append(Int32(0))
        expected.append(Int32(-1))
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try SoundTrigger.GenericSoundModel(from: &reader) == model)
    }

    @Test func rejectsAMissingUUID() throws {
        var parcel = Parcel()
        parcel.appendNullString()
        var reader = parcel.reader()
        #expect(throws: SoundTriggerError.invalidUUID(nil)) { try SoundTrigger.GenericSoundModel(from: &reader) }
    }
}
