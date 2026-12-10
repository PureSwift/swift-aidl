import Binder
import SystemPackage

#if canImport(Darwin)
import Darwin
#elseif canImport(Android)
import Android
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// `android.graphics.Bitmap`: an image's pixels and how to interpret them.
///
/// Matches `Bitmap.writeToParcel`, written by Android's native graphics code,
/// for ``AndroidRelease/current``:
///
/// | Release | Layout |
/// |---|---|
/// | 11 | header; color space as a length and raw bytes; pixels as a native blob, in place or a shared memory descriptor |
/// | 12 | color space as a byte array; pixels in place as a byte array, or a size and a `ParcelFileDescriptor` |
/// | 14 | a ``gainmap`` may follow |
/// | 16 | ``sourceId`` added before the pixels |
///
/// Pixels arrive either in place, copied into ``Pixels/bytes(_:)``, or in
/// shared memory as ``Pixels/sharedMemory(_:size:)``. A shared memory
/// descriptor read from a parcel that came through the driver was installed in
/// this process: read it with ``pixelData()`` and close it with ``close()``
/// when done, as with ``ParcelFileDescriptor``. Writing sends bytes in place,
/// which Java reads at any size within the transaction limit, and sends a
/// shared memory descriptor on as one.
public struct Bitmap: BinderParcelable, Sendable {

    /// Where the pixels are.
    public enum Pixels: Hashable, Sendable {

        /// The pixels, row after row of ``Bitmap/rowBytes`` each.
        case bytes([UInt8])

        /// A shared memory region holding `size` bytes of pixels.
        case sharedMemory(FileDescriptor, size: Int32)
    }

    /// Whether the receiver may change the pixels.
    public var isMutable = false

    /// Skia's `SkColorType`, such as `4` for RGBA 8888 or `2` for RGB 565.
    public var colorType: Int32

    /// Skia's `SkAlphaType`: `1` opaque, `2` premultiplied, `3` unpremultiplied.
    public var alphaType: Int32 = 2

    /// The serialized `SkColorSpace`, or `nil` for none.
    public var colorSpace: [UInt8]?

    public var width: Int32
    public var height: Int32

    /// Bytes from the start of one row to the next.
    public var rowBytes: Int32

    /// Pixels per inch, or `0` when unknown.
    public var density: Int32 = 0

    /// The ID of the bitmap the pixels were shared from, or `0`. Android 16 and
    /// later.
    public var sourceId: Int64 = 0

    public var pixels: Pixels

    /// The gain map for HDR display. Android 14 and later.
    public var gainmap: Gainmap? {
        get { gainmapBox?.value }
        set { gainmapBox = newValue.map(GainmapBox.init) }
    }

    private var gainmapBox: GainmapBox?

    public init(colorType: Int32, width: Int32, height: Int32, rowBytes: Int32, pixels: Pixels) {
        self.colorType = colorType
        self.width = width
        self.height = height
        self.rowBytes = rowBytes
        self.pixels = pixels
    }

    /// The pixels, mapping the shared memory to copy them when they are there.
    public func pixelData() throws -> [UInt8] {
        switch pixels {
        case let .bytes(bytes):
            return bytes
        case let .sharedMemory(fileDescriptor, size):
            return try SharedMemory.copy(fileDescriptor, count: Int(size))
        }
    }

    /// Close the shared memory descriptor, if the pixels are in one.
    public func close() throws {
        if case let .sharedMemory(fileDescriptor, _) = pixels { try fileDescriptor.close() }
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        isMutable = try reader.readInt32() != 0
        colorType = try reader.readInt32()
        alphaType = try reader.readInt32()
        if release >= .android12 {
            colorSpace = try reader.readBytes().flatMap { $0.isEmpty ? nil : $0 }
        } else {
            let size = try reader.readInt32()
            colorSpace = size > 0 ? Array(try reader.read(count: Int(size))) : nil
        }
        width = try reader.readInt32()
        height = try reader.readInt32()
        rowBytes = try reader.readInt32()
        density = try reader.readInt32()
        if release >= .android16 { sourceId = try reader.readInt64() }
        let blobType = try reader.readInt32()
        if release >= .android12 {
            switch blobType {
            case Self.inPlace:
                guard let bytes = try reader.readBytes() else { throw ParcelError.invalidLength(-1) }
                pixels = .bytes(bytes)
            case Self.sharedMemory:
                let size = try reader.readInt32()
                guard let descriptor = try reader.readPresent(ParcelFileDescriptor.self) else {
                    throw ParcelError.invalidLength(-1)
                }
                pixels = .sharedMemory(descriptor.fileDescriptor, size: size)
            default:
                throw ParcelError.invalidLength(blobType)
            }
        } else {
            let size = try Self.byteSize(colorType: colorType, width: width, height: height, rowBytes: rowBytes)
            switch blobType {
            case Self.inPlace:
                pixels = .bytes(Array(try reader.read(count: Int(size))))
            case Self.sharedMemory, Self.mutableSharedMemory:
                guard let descriptor = try reader.readFileDescriptor() else { throw ParcelError.invalidLength(-1) }
                pixels = .sharedMemory(descriptor, size: size)
            default:
                throw ParcelError.invalidLength(blobType)
            }
        }
        if release >= .android14, try reader.readBool() {
            gainmap = try reader.readPresent(Gainmap.self)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(isMutable)
        parcel.append(colorType)
        parcel.append(alphaType)
        if release >= .android12 {
            if let colorSpace { parcel.append(bytes: colorSpace) } else { parcel.appendNullBytes() }
        } else {
            parcel.append(Int32(colorSpace?.count ?? 0))
            if let colorSpace, !colorSpace.isEmpty { parcel.appendRaw(colorSpace) }
        }
        parcel.append(width)
        parcel.append(height)
        parcel.append(rowBytes)
        parcel.append(density)
        if release >= .android16 { parcel.append(sourceId) }
        switch pixels {
        case let .bytes(bytes):
            parcel.append(Self.inPlace)
            if release >= .android12 {
                parcel.append(bytes: bytes)
            } else {
                // Android 11 reads exactly the bitmap's byte size, with no length.
                let size = try Self.byteSize(colorType: colorType, width: width, height: height, rowBytes: rowBytes)
                guard bytes.count == size else { throw BitmapError.pixelCountMismatch(expected: size, actual: bytes.count) }
                parcel.appendRaw(bytes)
            }
        case let .sharedMemory(fileDescriptor, size):
            if release >= .android12 {
                parcel.append(Self.sharedMemory)
                parcel.append(size)
                parcel.append(Int32(1))  // not null
                try ParcelFileDescriptor(fileDescriptor).write(to: &parcel)
            } else {
                parcel.append(isMutable ? Self.mutableSharedMemory : Self.sharedMemory)
                parcel.append(fileDescriptor: fileDescriptor)
            }
        }
        if release >= .android14 {
            if let gainmap {
                parcel.append(true)
                try parcel.appendPresent(gainmap)
            } else {
                parcel.append(false)
            }
        }
    }

    /// `BlobType::IN_PLACE`, and the native `BLOB_INPLACE` on Android 11.
    static let inPlace: Int32 = 0

    /// `BlobType::ASHMEM`, and the native `BLOB_ASHMEM_IMMUTABLE` on Android 11.
    static let sharedMemory: Int32 = 1

    /// The native `BLOB_ASHMEM_MUTABLE` on Android 11.
    static let mutableSharedMemory: Int32 = 2

    /// Skia's `computeByteSize`: full rows, except the last, which ends at the
    /// last pixel. Android 11 doesn't write the size, so its reader computes it.
    static func byteSize(colorType: Int32, width: Int32, height: Int32, rowBytes: Int32) throws -> Int32 {
        guard let bytesPerPixel = android11BytesPerPixel[colorType] else { throw BitmapError.unknownColorType(colorType) }
        guard width > 0, height > 0, rowBytes >= width * bytesPerPixel else {
            throw BitmapError.invalidDimensions(width: width, height: height, rowBytes: rowBytes)
        }
        let (size, overflow) = rowBytes.multipliedReportingOverflow(by: height - 1)
        guard !overflow, size <= .max - width * bytesPerPixel else {
            throw BitmapError.invalidDimensions(width: width, height: height, rowBytes: rowBytes)
        }
        return size + width * bytesPerPixel
    }

    /// Bytes per pixel of each `SkColorType` in the Skia of Android 11.
    static let android11BytesPerPixel: [Int32: Int32] = [
        1: 1, 2: 2, 3: 2, 4: 4, 5: 4, 6: 4, 7: 4, 8: 4, 9: 4, 10: 4,
        11: 1, 12: 8, 13: 8, 14: 16, 15: 2, 16: 2, 17: 4, 18: 2, 19: 4, 20: 8,
    ]
}

extension Bitmap: Equatable {

    public static func == (lhs: Bitmap, rhs: Bitmap) -> Bool {
        lhs.isMutable == rhs.isMutable && lhs.colorType == rhs.colorType && lhs.alphaType == rhs.alphaType
            && lhs.colorSpace == rhs.colorSpace && lhs.width == rhs.width && lhs.height == rhs.height
            && lhs.rowBytes == rhs.rowBytes && lhs.density == rhs.density && lhs.sourceId == rhs.sourceId
            && lhs.pixels == rhs.pixels && lhs.gainmap == rhs.gainmap
    }
}

/// A ``Bitmap`` that cannot be read or written.
public enum BitmapError: Error, Equatable, Sendable {

    /// An Android 11 bitmap of a color type whose pixel size is unknown, so
    /// its in-place pixels cannot be measured.
    case unknownColorType(Int32)

    case invalidDimensions(width: Int32, height: Int32, rowBytes: Int32)

    /// Android 11 in-place pixels must be exactly the bitmap's byte size.
    case pixelCountMismatch(expected: Int32, actual: Int)
}

/// `android.graphics.Gainmap`: an image that brightens a ``Bitmap`` for HDR
/// displays. Android 14 and later.
///
/// Matches `Gainmap.writeToParcel` for ``AndroidRelease/current``: the gain
/// map image as a typed bitmap, then the native gain map info: ratio min and
/// max, gamma, SDR and HDR epsilons as RGB floats, the SDR and HDR display
/// ratios, and the base image type. Android 14 and 15 write a type after it.
public struct Gainmap: BinderParcelable, Equatable, Sendable {

    public var contents: Bitmap?
    public var ratioMin: [Float] = [1, 1, 1]
    public var ratioMax: [Float] = [2, 2, 2]
    public var gamma: [Float] = [1, 1, 1]
    public var epsilonSdr: [Float] = [0, 0, 0]
    public var epsilonHdr: [Float] = [0, 0, 0]
    public var displayRatioSdr: Float = 1
    public var displayRatioHdr: Float = 2
    public var baseImageType: Int32 = 0

    /// Android 14 and 15 only.
    public var type: Int32 = 0

    public init(contents: Bitmap?) {
        self.contents = contents
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(contents: try reader.readPresent(Bitmap.self))
        func rgb() throws -> [Float] { [try reader.readFloat(), try reader.readFloat(), try reader.readFloat()] }
        ratioMin = try rgb()
        ratioMax = try rgb()
        gamma = try rgb()
        epsilonSdr = try rgb()
        epsilonHdr = try rgb()
        displayRatioSdr = try reader.readFloat()
        displayRatioHdr = try reader.readFloat()
        baseImageType = try reader.readInt32()
        if AndroidRelease.current < .android16 { type = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(contents)
        for values in [ratioMin, ratioMax, gamma, epsilonSdr, epsilonHdr] {
            guard values.count == 3 else { throw ParcelError.invalidLength(Int32(values.count)) }
            for value in values { parcel.appendFloat(value) }
        }
        parcel.appendFloat(displayRatioSdr)
        parcel.appendFloat(displayRatioHdr)
        parcel.append(baseImageType)
        if AndroidRelease.current < .android16 { parcel.append(type) }
    }
}

/// Holds a ``Gainmap`` so a ``Bitmap`` can contain one.
private final class GainmapBox: Sendable {
    let value: Gainmap
    init(_ value: Gainmap) { self.value = value }
}

/// Reading pixels out of a shared memory descriptor.
enum SharedMemory {

    static func copy(_ fileDescriptor: FileDescriptor, count: Int) throws -> [UInt8] {
        guard count > 0 else { return [] }
        // `mmap` returns an optional pointer on Darwin and a non-optional one on
        // Android, and `MAP_FAILED`, `(void *)-1`, is not imported everywhere.
        let mapped: UnsafeMutableRawPointer? = mmap(nil, count, PROT_READ, MAP_SHARED, fileDescriptor.rawValue, 0)
        guard let address = mapped, Int(bitPattern: address) != -1 else {
            throw Errno(rawValue: errno)
        }
        defer { munmap(address, count) }
        return Array(UnsafeRawBufferPointer(start: address, count: count))
    }
}
