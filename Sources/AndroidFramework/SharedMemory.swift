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

/// `android.os.SharedMemory`: an ashmem or memfd region passed to another
/// process.
///
/// Matches `SharedMemory.writeToParcel`, unchanged from Android 11 through
/// 16: the descriptor as a binder file-descriptor object. Java finds the
/// region's size from the descriptor.
///
/// Like ``ParcelFileDescriptor``, this type does not own its descriptor:
/// writing sends a copy and leaves yours open, and a descriptor read from a
/// parcel that came through the driver is yours to close with ``close()``.
public struct SharedMemory: BinderParcelable, Hashable, Sendable {

    /// The region's descriptor.
    public var fileDescriptor: FileDescriptor

    public init(_ fileDescriptor: FileDescriptor) {
        self.fileDescriptor = fileDescriptor
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let fileDescriptor = try reader.readFileDescriptor() else { throw ParcelError.invalidLength(-1) }
        self.init(fileDescriptor)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(fileDescriptor: fileDescriptor)
    }

    /// Close the descriptor.
    public func close() throws {
        try fileDescriptor.close()
    }

    /// Copy the first `count` bytes of a shared memory region, as blobs and
    /// bitmap pixels in shared memory are read.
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
