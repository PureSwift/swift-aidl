@testable import AndroidFramework
import Binder
import Testing

/// `Region`, as native `Region_writeToParcel` writes it.
@Suite struct RegionTests {

    @Test func matchesNative() throws {
        // An L shape, as Skia bands it: a full-width band, then a narrower one.
        let region = Region(rects: [
            Rect(left: 0, top: 0, right: 100, bottom: 50),
            Rect(left: 0, top: 50, right: 40, bottom: 120),
        ])
        var parcel = Parcel()
        try region.write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(8))
        for value: Int32 in [0, 0, 100, 50, 0, 50, 40, 120] { expected.append(value) }
        #expect(parcel.bytes == expected.bytes)

        var reader = parcel.reader()
        #expect(try Region(from: &reader) == region)
        #expect(reader.isAtEnd)
    }

    @Test func emptyRegionIsAnEmptyArray() throws {
        var parcel = Parcel()
        try Region(Rect(left: 5, top: 5, right: 5, bottom: 9)).write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(0))
        #expect(parcel.bytes == expected.bytes)

        var reader = parcel.reader()
        #expect(try Region(from: &reader).isEmpty)
    }

    @Test func nullArrayReadsAsEmpty() throws {
        var parcel = Parcel()
        parcel.append(Int32(-1))
        var reader = parcel.reader()
        #expect(try Region(from: &reader) == Region())
        #expect(reader.isAtEnd)
    }

    @Test func rejectsPartialRectangle() throws {
        var parcel = Parcel()
        parcel.appendInt32Array([0, 0, 10])
        var reader = parcel.reader()
        #expect(throws: RegionError.partialRectangle(count: 3)) { try Region(from: &reader) }
    }
}
