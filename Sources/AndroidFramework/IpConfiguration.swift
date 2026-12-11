import Binder

/// `android.net.IpConfiguration`: how a network gets its IP settings and
/// proxy.
///
/// Matches `IpConfiguration.writeToParcel`, unchanged from Android 11 through
/// 16: the two enums by name, then the static IP configuration and the proxy
/// as parcelables.
public struct IpConfiguration: BinderParcelable, Hashable, Sendable {

    /// `IpConfiguration.IpAssignment`.
    public enum IpAssignment: String, Hashable, Sendable, CaseIterable {
        case `static` = "STATIC"
        case dhcp = "DHCP"
        case unassigned = "UNASSIGNED"
    }

    /// `IpConfiguration.ProxySettings`.
    public enum ProxySettings: String, Hashable, Sendable, CaseIterable {
        case none = "NONE"
        case `static` = "STATIC"
        case unassigned = "UNASSIGNED"
        case pac = "PAC"
    }

    public var ipAssignment: IpAssignment
    public var proxySettings: ProxySettings
    public var staticIpConfiguration: StaticIpConfiguration?
    public var httpProxy: ProxyInfo?

    public init(
        ipAssignment: IpAssignment = .unassigned, proxySettings: ProxySettings = .unassigned,
        staticIpConfiguration: StaticIpConfiguration? = nil, httpProxy: ProxyInfo? = nil
    ) {
        self.ipAssignment = ipAssignment
        self.proxySettings = proxySettings
        self.staticIpConfiguration = staticIpConfiguration
        self.httpProxy = httpProxy
    }

    public init(from reader: inout Parcel.Reader) throws {
        // `valueOf` throws for a null or unknown name, as this does.
        let assignment = try reader.readString()
        guard let ipAssignment = assignment.flatMap(IpAssignment.init(rawValue:)) else {
            throw IpConfigurationError.unknownIpAssignment(assignment)
        }
        let settings = try reader.readString()
        guard let proxySettings = settings.flatMap(ProxySettings.init(rawValue:)) else {
            throw IpConfigurationError.unknownProxySettings(settings)
        }
        self.init(
            ipAssignment: ipAssignment, proxySettings: proxySettings,
            staticIpConfiguration: try reader.readParcelable(StaticIpConfiguration.self),
            httpProxy: try reader.readParcelable(ProxyInfo.self)
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(ipAssignment.rawValue)
        parcel.append(proxySettings.rawValue)
        try parcel.appendParcelable(staticIpConfiguration)
        try parcel.appendParcelable(httpProxy)
    }
}

/// Errors reading an ``IpConfiguration``.
public enum IpConfigurationError: Error, Equatable, Sendable {

    /// The IP assignment name is null or not one Java knows.
    case unknownIpAssignment(String?)

    /// The proxy settings name is null or not one Java knows.
    case unknownProxySettings(String?)
}
