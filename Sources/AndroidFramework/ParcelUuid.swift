import Binder
#if canImport(Foundation)
import Foundation
#endif

/// `android.os.ParcelUuid`: a UUID.
///
/// Matches `ParcelUuid.writeToParcel`: Java's `UUID` most significant 64 bits,
/// then its least significant 64 bits, each as an `int64`.
public struct ParcelUuid: BinderParcelable, Hashable, Sendable {

    /// The first eight bytes of the UUID, big-endian, as Java's
    /// `getMostSignificantBits()` returns them.
    public var mostSignificantBits: Int64

    /// The last eight bytes of the UUID, big-endian.
    public var leastSignificantBits: Int64

    public init(mostSignificantBits: Int64, leastSignificantBits: Int64) {
        self.mostSignificantBits = mostSignificantBits
        self.leastSignificantBits = leastSignificantBits
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.mostSignificantBits = try reader.readInt64()
        self.leastSignificantBits = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(mostSignificantBits)
        parcel.append(leastSignificantBits)
    }
}

#if canImport(Foundation)
public extension ParcelUuid {

    init(_ uuid: UUID) {
        let bytes = withUnsafeBytes(of: uuid.uuid) { Array($0) }
        self.init(
            mostSignificantBits: Self.bigEndianValue(bytes[0 ..< 8]),
            leastSignificantBits: Self.bigEndianValue(bytes[8 ..< 16])
        )
    }

    var uuid: UUID {
        var bytes = [UInt8]()
        for bits in [mostSignificantBits, leastSignificantBits] {
            withUnsafeBytes(of: UInt64(bitPattern: bits).bigEndian) { bytes.append(contentsOf: $0) }
        }
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }

    private static func bigEndianValue(_ bytes: ArraySlice<UInt8>) -> Int64 {
        Int64(bitPattern: bytes.reduce(UInt64(0)) { $0 << 8 | UInt64($1) })
    }
}
#endif
