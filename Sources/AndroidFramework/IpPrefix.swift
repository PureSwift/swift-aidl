import Binder

/// `android.net.IpPrefix`: a range of IP addresses, such as `192.168.0.0/16`.
///
/// Matches `IpPrefix.writeToParcel`, unchanged from Android 11 through 16:
/// the address as a byte array, then the prefix length as an `int32`.
public struct IpPrefix: BinderParcelable, Hashable, Sendable {

    /// Four bytes for IPv4, sixteen for IPv6. Java does not allow nil.
    public var address: [UInt8]?

    /// In bits.
    public var prefixLength: Int32

    public init(address: [UInt8]?, prefixLength: Int32) {
        self.address = address
        self.prefixLength = prefixLength
    }

    public init(from reader: inout Parcel.Reader) throws {
        address = try reader.readBytes()
        prefixLength = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        if let address { parcel.append(bytes: address) } else { parcel.appendNullBytes() }
        parcel.append(prefixLength)
    }
}
