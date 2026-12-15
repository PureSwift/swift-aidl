import Binder

/// `com.android.internal.net.VpnConfig`: how to set up a VPN that an app
/// provides.
///
/// Matches `VpnConfig.writeToParcel` for ``AndroidRelease/current``: the
/// user, interface and session as strings, the MTU as an `int32`, the
/// addresses and routes with `writeTypedList`, four string lists, the intent
/// as `writeParcelable` writes a ``PendingIntent``, the start time as an
/// `int64`, the flags as `int32`s, two of them added in Android 13, the
/// networks with `writeTypedArray`, then the proxy as `writeParcelable`
/// writes a ``ProxyInfo``.
public struct VpnConfig: BinderParcelable, Equatable, Sendable {

    /// The package of the app that provides it.
    public var user: String?

    /// Such as `"tun0"`.
    public var interfaceName: String?

    /// What to call it when showing it to the user.
    public var session: String?

    /// `-1` for the default.
    public var mtu: Int32
    public var addresses: [LinkAddress]?
    public var routes: [RouteInfo]?
    public var dnsServers: [String?]?
    public var searchDomains: [String?]?

    /// The packages that use the VPN, or nil for all but the disallowed ones.
    public var allowedApplications: [String?]?
    public var disallowedApplications: [String?]?
    public var configureIntent: PendingIntent?

    /// Milliseconds of elapsed realtime since boot, or `-1` if it has not
    /// started.
    public var startTime: Int64
    public var isLegacy: Bool

    /// Whether the app reads the tunnel in blocking mode.
    public var isBlocking: Bool
    public var allowsBypass: Bool
    public var allowsIPv4: Bool
    public var allowsIPv6: Bool
    public var isMetered: Bool

    /// Not written before Android 13, like the next.
    public var requiresInternetValidation: Bool
    public var excludesLocalRoutes: Bool

    /// Nil for the system default.
    public var underlyingNetworks: [Network]?
    public var proxyInfo: ProxyInfo?

    public init(
        user: String?, interfaceName: String? = nil, session: String? = nil, mtu: Int32 = -1,
        addresses: [LinkAddress]? = [], routes: [RouteInfo]? = [], dnsServers: [String?]? = nil,
        searchDomains: [String?]? = nil, allowedApplications: [String?]? = nil,
        disallowedApplications: [String?]? = nil, configureIntent: PendingIntent? = nil, startTime: Int64 = -1,
        isLegacy: Bool = false, isBlocking: Bool = false, allowsBypass: Bool = false, allowsIPv4: Bool = false,
        allowsIPv6: Bool = false, isMetered: Bool = true, requiresInternetValidation: Bool = false,
        excludesLocalRoutes: Bool = false, underlyingNetworks: [Network]? = nil, proxyInfo: ProxyInfo? = nil
    ) {
        self.user = user
        self.interfaceName = interfaceName
        self.session = session
        self.mtu = mtu
        self.addresses = addresses
        self.routes = routes
        self.dnsServers = dnsServers
        self.searchDomains = searchDomains
        self.allowedApplications = allowedApplications
        self.disallowedApplications = disallowedApplications
        self.configureIntent = configureIntent
        self.startTime = startTime
        self.isLegacy = isLegacy
        self.isBlocking = isBlocking
        self.allowsBypass = allowsBypass
        self.allowsIPv4 = allowsIPv4
        self.allowsIPv6 = allowsIPv6
        self.isMetered = isMetered
        self.requiresInternetValidation = requiresInternetValidation
        self.excludesLocalRoutes = excludesLocalRoutes
        self.underlyingNetworks = underlyingNetworks
        self.proxyInfo = proxyInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        user = try reader.readString()
        interfaceName = try reader.readString()
        session = try reader.readString()
        mtu = try reader.readInt32()
        addresses = try reader.readTypedArray(LinkAddress.self)
        routes = try reader.readTypedArray(RouteInfo.self)
        dnsServers = try reader.readStringArray()
        searchDomains = try reader.readStringArray()
        allowedApplications = try reader.readStringArray()
        disallowedApplications = try reader.readStringArray()
        configureIntent = try reader.readParcelable(PendingIntent.self)
        startTime = try reader.readInt64()
        isLegacy = try reader.readInt32() != 0
        isBlocking = try reader.readInt32() != 0
        allowsBypass = try reader.readInt32() != 0
        allowsIPv4 = try reader.readInt32() != 0
        allowsIPv6 = try reader.readInt32() != 0
        isMetered = try reader.readInt32() != 0
        requiresInternetValidation = AndroidRelease.current >= .android13 ? try reader.readInt32() != 0 : false
        excludesLocalRoutes = AndroidRelease.current >= .android13 ? try reader.readInt32() != 0 : false
        underlyingNetworks = try reader.readTypedArray(Network.self)
        proxyInfo = try reader.readParcelable(ProxyInfo.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(user)
        parcel.appendOptionalString(interfaceName)
        parcel.appendOptionalString(session)
        parcel.append(mtu)
        try parcel.appendTypedArray(addresses)
        try parcel.appendTypedArray(routes)
        parcel.appendStringArray(dnsServers)
        parcel.appendStringArray(searchDomains)
        parcel.appendStringArray(allowedApplications)
        parcel.appendStringArray(disallowedApplications)
        try parcel.appendParcelable(configureIntent)
        parcel.append(startTime)
        parcel.append(Int32(isLegacy ? 1 : 0))
        parcel.append(Int32(isBlocking ? 1 : 0))
        parcel.append(Int32(allowsBypass ? 1 : 0))
        parcel.append(Int32(allowsIPv4 ? 1 : 0))
        parcel.append(Int32(allowsIPv6 ? 1 : 0))
        parcel.append(Int32(isMetered ? 1 : 0))
        if AndroidRelease.current >= .android13 {
            parcel.append(Int32(requiresInternetValidation ? 1 : 0))
            parcel.append(Int32(excludesLocalRoutes ? 1 : 0))
        }
        try parcel.appendTypedArray(underlyingNetworks)
        try parcel.appendParcelable(proxyInfo)
    }
}
