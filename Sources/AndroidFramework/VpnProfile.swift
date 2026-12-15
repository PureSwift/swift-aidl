import Binder

/// `com.android.internal.net.VpnProfile`: a VPN the user or an app set up,
/// for the system to connect.
///
/// Matches `VpnProfile.writeToParcel` for ``AndroidRelease/current``: the
/// fields in the order of the properties, with the proxy as `writeParcelable`
/// writes a ``ProxyInfo`` and the algorithms with `writeList`. Android 13
/// adds three fields and 14 two more.
public struct VpnProfile: BinderParcelable, Equatable, Sendable {

    /// Where the profile is kept in the keystore.
    public var key: String?
    public var name: String?

    /// `VpnProfile.TYPE_*`, such as `TYPE_IKEV2_IPSEC_PSK` (`7`).
    public var type: Int32
    public var server: String?
    public var username: String?
    public var password: String?

    /// Separated by spaces, like ``searchDomains`` and ``routes``.
    public var dnsServers: String?
    public var searchDomains: String?
    public var routes: String?

    /// Encrypt PPTP.
    public var usesMppe: Bool
    public var l2tpSecret: String?
    public var ipsecIdentifier: String?

    /// The private key or pre-shared key.
    public var ipsecSecret: String?
    public var ipsecUserCertificate: String?
    public var ipsecCACertificate: String?
    public var ipsecServerCertificate: String?
    public var savesLogin: Bool
    public var proxy: ProxyInfo?

    /// Such as `"rfc4106(gcm(aes))"`.
    public var allowedAlgorithms: [String]?
    public var isBypassable: Bool
    public var isMetered: Bool
    public var maxMtu: Int32

    /// Whether the keys are here rather than in the keystore.
    public var areAuthParamsInline: Bool
    public var isRestrictedToTestNetworks: Bool

    /// Not written before Android 13, like the next two.
    public var excludesLocalRoutes: Bool
    public var requiresInternetValidation: Bool

    /// An `IkeTunnelConnectionParams`, as the bundle Java makes of it.
    public var ikeTunnelConnectionParams: PersistableBundle?

    /// Not written before Android 14, like the next.
    public var isAutomaticNattKeepaliveTimerEnabled: Bool
    public var isAutomaticIPVersionSelectionEnabled: Bool

    public init(
        key: String?, name: String? = "", type: Int32 = 0, server: String? = "", username: String? = "",
        password: String? = "", dnsServers: String? = "", searchDomains: String? = "", routes: String? = "",
        usesMppe: Bool = true, l2tpSecret: String? = "", ipsecIdentifier: String? = "",
        ipsecSecret: String? = "", ipsecUserCertificate: String? = "", ipsecCACertificate: String? = "",
        ipsecServerCertificate: String? = "", savesLogin: Bool = false, proxy: ProxyInfo? = nil,
        allowedAlgorithms: [String]? = [], isBypassable: Bool = false, isMetered: Bool = false,
        maxMtu: Int32 = 1360, areAuthParamsInline: Bool = false, isRestrictedToTestNetworks: Bool = false,
        excludesLocalRoutes: Bool = false, requiresInternetValidation: Bool = false,
        ikeTunnelConnectionParams: PersistableBundle? = nil, isAutomaticNattKeepaliveTimerEnabled: Bool = false,
        isAutomaticIPVersionSelectionEnabled: Bool = false
    ) {
        self.key = key
        self.name = name
        self.type = type
        self.server = server
        self.username = username
        self.password = password
        self.dnsServers = dnsServers
        self.searchDomains = searchDomains
        self.routes = routes
        self.usesMppe = usesMppe
        self.l2tpSecret = l2tpSecret
        self.ipsecIdentifier = ipsecIdentifier
        self.ipsecSecret = ipsecSecret
        self.ipsecUserCertificate = ipsecUserCertificate
        self.ipsecCACertificate = ipsecCACertificate
        self.ipsecServerCertificate = ipsecServerCertificate
        self.savesLogin = savesLogin
        self.proxy = proxy
        self.allowedAlgorithms = allowedAlgorithms
        self.isBypassable = isBypassable
        self.isMetered = isMetered
        self.maxMtu = maxMtu
        self.areAuthParamsInline = areAuthParamsInline
        self.isRestrictedToTestNetworks = isRestrictedToTestNetworks
        self.excludesLocalRoutes = excludesLocalRoutes
        self.requiresInternetValidation = requiresInternetValidation
        self.ikeTunnelConnectionParams = ikeTunnelConnectionParams
        self.isAutomaticNattKeepaliveTimerEnabled = isAutomaticNattKeepaliveTimerEnabled
        self.isAutomaticIPVersionSelectionEnabled = isAutomaticIPVersionSelectionEnabled
    }

    public init(from reader: inout Parcel.Reader) throws {
        key = try reader.readString()
        name = try reader.readString()
        type = try reader.readInt32()
        server = try reader.readString()
        username = try reader.readString()
        password = try reader.readString()
        dnsServers = try reader.readString()
        searchDomains = try reader.readString()
        routes = try reader.readString()
        usesMppe = try reader.readInt32() != 0
        l2tpSecret = try reader.readString()
        ipsecIdentifier = try reader.readString()
        ipsecSecret = try reader.readString()
        ipsecUserCertificate = try reader.readString()
        ipsecCACertificate = try reader.readString()
        ipsecServerCertificate = try reader.readString()
        savesLogin = try reader.readInt32() != 0
        proxy = try reader.readParcelable(ProxyInfo.self)
        allowedAlgorithms = try reader.readStringValueList()
        isBypassable = try reader.readBool()
        isMetered = try reader.readBool()
        maxMtu = try reader.readInt32()
        areAuthParamsInline = try reader.readBool()
        isRestrictedToTestNetworks = try reader.readBool()
        excludesLocalRoutes = AndroidRelease.current >= .android13 ? try reader.readBool() : false
        requiresInternetValidation = AndroidRelease.current >= .android13 ? try reader.readBool() : false
        ikeTunnelConnectionParams = AndroidRelease.current >= .android13 ? try reader.readParcelable(PersistableBundle.self) : nil
        isAutomaticNattKeepaliveTimerEnabled = AndroidRelease.current >= .android14 ? try reader.readBool() : false
        isAutomaticIPVersionSelectionEnabled = AndroidRelease.current >= .android14 ? try reader.readBool() : false
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(key)
        parcel.appendOptionalString(name)
        parcel.append(type)
        parcel.appendOptionalString(server)
        parcel.appendOptionalString(username)
        parcel.appendOptionalString(password)
        parcel.appendOptionalString(dnsServers)
        parcel.appendOptionalString(searchDomains)
        parcel.appendOptionalString(routes)
        parcel.append(Int32(usesMppe ? 1 : 0))
        parcel.appendOptionalString(l2tpSecret)
        parcel.appendOptionalString(ipsecIdentifier)
        parcel.appendOptionalString(ipsecSecret)
        parcel.appendOptionalString(ipsecUserCertificate)
        parcel.appendOptionalString(ipsecCACertificate)
        parcel.appendOptionalString(ipsecServerCertificate)
        parcel.append(Int32(savesLogin ? 1 : 0))
        try parcel.appendParcelable(proxy)
        try parcel.appendStringValueList(allowedAlgorithms)
        parcel.append(isBypassable)
        parcel.append(isMetered)
        parcel.append(maxMtu)
        parcel.append(areAuthParamsInline)
        parcel.append(isRestrictedToTestNetworks)
        if AndroidRelease.current >= .android13 {
            parcel.append(excludesLocalRoutes)
            parcel.append(requiresInternetValidation)
            try parcel.appendParcelable(ikeTunnelConnectionParams)
        }
        if AndroidRelease.current >= .android14 {
            parcel.append(isAutomaticNattKeepaliveTimerEnabled)
            parcel.append(isAutomaticIPVersionSelectionEnabled)
        }
    }
}
