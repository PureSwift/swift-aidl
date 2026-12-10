@testable import AndroidFramework
import Binder
import Foundation
import SystemPackage
import Testing

/// `Bitmap` and `Gainmap`, as Android's native graphics code writes them in
/// each release.
@Suite struct BitmapTests {

    private let pixels: [UInt8] = Array(0 ..< 16)

    /// 2×2 RGBA 8888, with a five-byte color space to exercise padding.
    private var bitmap: Bitmap {
        var bitmap = Bitmap(colorType: 4, width: 2, height: 2, rowBytes: 8, pixels: .bytes(pixels))
        bitmap.colorSpace = [1, 2, 3, 4, 5]
        bitmap.density = 420
        return bitmap
    }

    private func header(_ release: AndroidRelease, _ p: inout Parcel) {
        p.append(Int32(0)); p.append(Int32(4)); p.append(Int32(2))  // immutable, RGBA 8888, premultiplied
        if release == .android11 {
            p.append(Int32(5)); p.appendRaw([1, 2, 3, 4, 5])
        } else {
            p.append(bytes: [1, 2, 3, 4, 5])
        }
        p.append(Int32(2)); p.append(Int32(2)); p.append(Int32(8)); p.append(Int32(420))
        if release >= .android16 { p.append(Int64(0)) }  // source ID
    }

    @Test(arguments: AndroidRelease.allCases)
    func inPlaceMatchesNative(release: AndroidRelease) throws {
        var expected = Parcel()
        header(release, &expected)
        expected.append(Int32(0))  // in place
        if release == .android11 { expected.appendRaw(pixels) } else { expected.append(bytes: pixels) }
        if release >= .android14 { expected.append(Int32(0)) }  // no gainmap
        let bitmap = bitmap
        try AndroidRelease.$scoped.withValue(release) {
            var parcel = Parcel()
            try bitmap.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
            var reader = parcel.reader()
            let read = try Bitmap(from: &reader)
            #expect(reader.isAtEnd)
            #expect(read == bitmap)
            #expect(try read.pixelData() == pixels)
        }
    }

    @Test(arguments: [AndroidRelease.android11, .android12, .android16])
    func sharedMemoryIsMappedOnDemand(release: AndroidRelease) throws {
        let path = FilePath(FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).path)
        let descriptor = try FileDescriptor.open(
            path, .readWrite, options: [.create, .truncate], permissions: [.ownerReadWrite]
        )
        defer {
            try? descriptor.close()
            try? FileManager.default.removeItem(atPath: path.string)
        }
        _ = try descriptor.writeAll(pixels)

        var shared = bitmap
        shared.pixels = .sharedMemory(descriptor, size: 16)
        var expected = Parcel()
        header(release, &expected)
        if release == .android11 {
            expected.append(Int32(1))  // BLOB_ASHMEM_IMMUTABLE
            expected.append(fileDescriptor: descriptor)
        } else {
            expected.append(Int32(1)); expected.append(Int32(16))  // ASHMEM, size
            expected.append(Int32(1)); expected.append(Int32(0))  // present, no comm channel
            expected.append(fileDescriptor: descriptor)
        }
        if release >= .android14 { expected.append(Int32(0)) }

        try AndroidRelease.$scoped.withValue(release) {
            var parcel = Parcel()
            try shared.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
            #expect(parcel.objectOffsets.count == 1)
            var reader = parcel.reader()
            let read = try Bitmap(from: &reader)
            #expect(read == shared)
            #expect(try read.pixelData() == pixels)
        }
    }

    @Test func android11NeedsExactPixelCount() throws {
        var short = bitmap
        short.pixels = .bytes([0, 1, 2])
        AndroidRelease.$scoped.withValue(.android11) {
            var parcel = Parcel()
            #expect(throws: BitmapError.pixelCountMismatch(expected: 16, actual: 3)) { try short.write(to: &parcel) }
        }
        // A last row may end at its last pixel rather than at the row stride.
        #expect(try Bitmap.byteSize(colorType: 2, width: 3, height: 2, rowBytes: 8) == 14)
        #expect(throws: BitmapError.unknownColorType(99)) {
            try Bitmap.byteSize(colorType: 99, width: 1, height: 1, rowBytes: 4)
        }
    }

    @Test(arguments: [AndroidRelease.android14, .android15, .android16])
    func gainmapFollowsTheBitmap(release: AndroidRelease) throws {
        var gainmap = Gainmap(contents: Bitmap(colorType: 1, width: 2, height: 2, rowBytes: 2, pixels: .bytes([1, 2, 3, 4])))
        gainmap.ratioMax = [4, 4, 4]
        gainmap.displayRatioHdr = 4
        if release < .android16 { gainmap.type = 1 }
        var withGainmap = bitmap
        withGainmap.gainmap = gainmap

        try AndroidRelease.$scoped.withValue(release) {
            var parcel = Parcel()
            try withGainmap.write(to: &parcel)
            var expected = Parcel()
            header(release, &expected)
            expected.append(Int32(0)); expected.append(bytes: pixels)
            expected.append(Int32(1))  // has gainmap
            expected.append(Int32(1))  // the gainmap, as a typed object
            expected.append(Int32(1))  // its image, as a typed object
            // The gain map image: immutable alpha 8, no color space, 2×2.
            expected.append(Int32(0)); expected.append(Int32(1)); expected.append(Int32(2))
            expected.appendNullBytes()
            expected.append(Int32(2)); expected.append(Int32(2)); expected.append(Int32(2)); expected.append(Int32(0))
            if release >= .android16 { expected.append(Int64(0)) }
            expected.append(Int32(0)); expected.append(bytes: [1, 2, 3, 4])
            expected.append(Int32(0))  // the gain map image has no gain map
            for value: Float in [1, 1, 1, 4, 4, 4, 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 4] { expected.appendFloat(value) }
            expected.append(Int32(0))  // base image type
            if release < .android16 { expected.append(Int32(1)) }  // type
            #expect(parcel.bytes == expected.bytes)
            var reader = parcel.reader()
            #expect(try Bitmap(from: &reader) == withGainmap)
            #expect(reader.isAtEnd)
        }
    }
}
