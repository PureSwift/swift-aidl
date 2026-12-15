import Binder

/// `android.net.RouteInfo`: where to send traffic for a range of addresses.
///
/// Matches `RouteInfo.writeToParcel`, unchanged from Android 11 through 16:
/// the destination as `writeParcelable` writes an ``IpPrefix``, the gateway
/// as a byte array, the interface as a string, then the type and MTU as
/// `int32`s.
public struct RouteInfo: BinderParcelable, Hashable, Sendable {

    public var destination: IpPrefix?

    /// Four bytes for IPv4, sixteen for IPv6, all zero for a route with no
    /// gateway.
    public var gateway: [UInt8]?

    /// Such as `"wlan0"`.
    public var interfaceName: String?

    /// `RTN_UNICAST` (`1`), `RTN_UNREACHABLE` (`7`) or `RTN_THROW` (`9`).
    public var type: Int32

    /// `0` if not set.
    public var mtu: Int32

    public init(
        destination: IpPrefix?, gateway: [UInt8]?, interfaceName: String? = nil, type: Int32 = 1, mtu: Int32 = 0
    ) {
        self.destination = destination
        self.gateway = gateway
        self.interfaceName = interfaceName
        self.type = type
        self.mtu = mtu
    }

    public init(from reader: inout Parcel.Reader) throws {
        destination = try reader.readParcelable(IpPrefix.self)
        gateway = try reader.readBytes()
        interfaceName = try reader.readString()
        type = try reader.readInt32()
        mtu = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(destination)
        if let gateway { parcel.append(bytes: gateway) } else { parcel.appendNullBytes() }
        parcel.appendOptionalString(interfaceName)
        parcel.append(type)
        parcel.append(mtu)
    }
}
