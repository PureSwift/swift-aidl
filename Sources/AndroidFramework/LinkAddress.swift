import Binder

/// `android.net.LinkAddress`: an IP address with its prefix length, flags,
/// scope and lifetimes.
///
/// Matches `LinkAddress.writeToParcel`, unchanged from Android 11 through 16:
/// the address bytes as a byte array, the prefix length, the flags, the scope,
/// then the deprecation and expiration times.
public struct LinkAddress: BinderParcelable, Hashable, Sendable {

    /// `LIFETIME_UNKNOWN`.
    public static let unknownLifetime: Int64 = -1

    /// Four bytes for IPv4, sixteen for IPv6. Empty when Java read a null or
    /// invalid address.
    public var address: [UInt8]
    public var prefixLength: Int32

    /// `IFA_F_*`.
    public var flags: Int32

    /// `RT_SCOPE_*`.
    public var scope: Int32

    /// In milliseconds since boot, or ``unknownLifetime``.
    public var deprecationTime: Int64
    public var expirationTime: Int64

    public init(
        address: [UInt8], prefixLength: Int32, flags: Int32 = 0, scope: Int32 = 0,
        deprecationTime: Int64 = LinkAddress.unknownLifetime, expirationTime: Int64 = LinkAddress.unknownLifetime
    ) {
        self.address = address
        self.prefixLength = prefixLength
        self.flags = flags
        self.scope = scope
        self.deprecationTime = deprecationTime
        self.expirationTime = expirationTime
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            address: try reader.readBytes() ?? [], prefixLength: try reader.readInt32(),
            flags: try reader.readInt32(), scope: try reader.readInt32(),
            deprecationTime: try reader.readInt64(), expirationTime: try reader.readInt64()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(bytes: address)
        parcel.append(prefixLength)
        parcel.append(flags)
        parcel.append(scope)
        parcel.append(deprecationTime)
        parcel.append(expirationTime)
    }
}
