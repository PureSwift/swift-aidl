import Binder

/// `android.net.StaticIpConfiguration`: a static IP address, gateway, DNS
/// servers and search domains.
///
/// Matches `StaticIpConfiguration.writeToParcel`, unchanged from Android 11
/// through 16: the address as a `LinkAddress` parcelable, the gateway, a count
/// and the DNS servers, then the domains. Addresses are written with
/// `InetAddressUtils.parcelInetAddress`, which since Android 12 follows an
/// IPv6 address with its scope ID; see ``Address``.
public struct StaticIpConfiguration: BinderParcelable, Hashable, Sendable {

    /// An `InetAddress`, as `InetAddressUtils.parcelInetAddress` writes one:
    /// the bytes as a byte array, then, since Android 12 and for IPv6 only,
    /// whether there is a scope ID, and the scope ID when there is one.
    public struct Address: Hashable, Sendable {

        /// Four bytes for IPv4, sixteen for IPv6.
        public var bytes: [UInt8]

        /// The IPv6 scope ID, `0` for none. Lost before Android 12.
        public var scopeID: Int32

        public init(bytes: [UInt8], scopeID: Int32 = 0) {
            self.bytes = bytes
            self.scopeID = scopeID
        }

        static func read(from reader: inout Parcel.Reader) throws -> Address? {
            guard let bytes = try reader.readBytes() else { return nil }
            guard bytes.count == 16, AndroidRelease.current >= .android12 else { return Address(bytes: bytes) }
            return Address(bytes: bytes, scopeID: try reader.readBool() ? try reader.readInt32() : 0)
        }

        static func write(_ address: Address?, to parcel: inout Parcel) {
            guard let address else {
                parcel.append(Int32(-1))
                return
            }
            parcel.append(bytes: address.bytes)
            guard address.bytes.count == 16, AndroidRelease.current >= .android12 else { return }
            parcel.append(address.scopeID != 0)
            if address.scopeID != 0 { parcel.append(address.scopeID) }
        }
    }

    public var ipAddress: LinkAddress?
    public var gateway: Address?
    public var dnsServers: [Address]
    public var domains: String?

    public init(ipAddress: LinkAddress? = nil, gateway: Address? = nil, dnsServers: [Address] = [], domains: String? = nil) {
        self.ipAddress = ipAddress
        self.gateway = gateway
        self.dnsServers = dnsServers
        self.domains = domains
    }

    /// Null DNS servers, which Java keeps, are dropped.
    public init(from reader: inout Parcel.Reader) throws {
        self.init(ipAddress: try reader.readParcelable(LinkAddress.self), gateway: try Address.read(from: &reader))
        for _ in 0 ..< max(try reader.readInt32(), 0) {
            if let server = try Address.read(from: &reader) { dnsServers.append(server) }
        }
        domains = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(ipAddress)
        Address.write(gateway, to: &parcel)
        parcel.append(Int32(dnsServers.count))
        for server in dnsServers { Address.write(server, to: &parcel) }
        parcel.appendOptionalString(domains)
    }
}
