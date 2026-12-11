import Binder

/// `android.net.MacAddress`: a 48-bit MAC address.
///
/// Matches `MacAddress.writeToParcel`: the address as an `int64`, its first
/// byte most significant.
public struct MacAddress: BinderParcelable, Hashable, Sendable, CustomStringConvertible {

    /// The address in the low 48 bits.
    public var rawValue: Int64

    public init(rawValue: Int64) {
        self.rawValue = rawValue
    }

    /// An address from its six bytes, or `nil` for another count.
    public init?(bytes: [UInt8]) {
        guard bytes.count == 6 else { return nil }
        self.rawValue = bytes.reduce(0) { $0 << 8 | Int64($1) }
    }

    /// An address from text such as `00:11:22:aa:bb:cc`, or `nil` when it is
    /// not six colon-separated hexadecimal bytes.
    public init?(_ text: String) {
        let parts = text.split(separator: ":", omittingEmptySubsequences: false)
        let bytes = parts.compactMap { $0.count == 2 ? UInt8($0, radix: 16) : nil }
        guard parts.count == 6, bytes.count == 6 else { return nil }
        self.init(bytes: bytes)
    }

    /// The six bytes, first to last.
    public var bytes: [UInt8] {
        (0 ..< 6).map { UInt8(truncatingIfNeeded: rawValue >> (8 * (5 - $0))) }
    }

    /// Lowercase hexadecimal bytes separated by colons, as Java's `toString`.
    public var description: String {
        bytes.map { byte in
            let hex = String(byte, radix: 16)
            return hex.count == 1 ? "0" + hex : hex
        }.joined(separator: ":")
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.rawValue = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(rawValue)
    }
}
