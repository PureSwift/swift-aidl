import Binder

/// `android.net.wifi.WifiInfo`: a Wi-Fi connection.
///
/// Matches `WifiInfo.writeToParcel` for ``AndroidRelease/current``. Releases
/// from 12 to 15 add fields, some of them among the others.
///
/// The system hides what the caller may not know, such as the SSID without
/// the location permission.
public struct WifiInfo: BinderParcelable, Equatable, Sendable {

    /// The saved network, or `-1`.
    public var networkId: Int32 = -1

    /// In dBm, or `-127` when not known.
    public var rssi: Int32 = -127

    /// In Mbps, or `-1` when not known, as are the next two.
    public var linkSpeed: Int32 = -1

    public var txLinkSpeed: Int32 = -1
    public var rxLinkSpeed: Int32 = -1

    /// In MHz.
    public var frequency: Int32 = -1

    /// Four bytes for IPv4, sixteen for IPv6.
    public var ipAddress: [UInt8]?

    public var ssid: WifiSsid?

    /// The access point's address.
    public var bssid: String?

    /// The device's address, or `02:00:00:00:00:00` when the caller may not
    /// know it.
    public var macAddress: String? = "02:00:00:00:00:00"

    /// The network says that it is metered.
    public var isMetered = false

    /// The network is not saved.
    public var isEphemeral = false

    public var isTrusted = false

    /// Android 12 and later.
    public var isOemPaid = false

    /// Android 12 and later.
    public var isOemPrivate = false

    /// Part of the carrier's mobile network. Android 12 and later.
    public var isCarrierMerged = false

    /// From `0` to `60`.
    public var score: Int32 = 0

    /// Android 13 and later.
    public var isUsable = true

    /// Packets in total, with the rate a second next to each total.
    public var txSuccess: Int64 = 0

    public var txSuccessPerSecond: Double = 0
    public var txRetries: Int64 = 0
    public var txRetriesPerSecond: Double = 0
    public var txBad: Int64 = 0
    public var txBadPerSecond: Double = 0
    public var rxSuccess: Int64 = 0
    public var rxSuccessPerSecond: Double = 0
    public var supplicantState: SupplicantState = .uninitialized

    /// For signing up with a Passpoint provider.
    public var isOsuAccessPoint = false

    /// The app that asked for the network.
    public var requestingPackageName: String?

    /// The Passpoint provider, as is the next.
    public var fqdn: String?

    public var providerFriendlyName: String?

    /// `ScanResult.WIFI_STANDARD_*`.
    public var wifiStandard: Int32 = 0

    /// In Mbps, or `-1` when not known.
    public var maxSupportedTxLinkSpeed: Int32 = -1

    public var maxSupportedRxLinkSpeed: Int32 = -1
    public var passpointUniqueId: String?

    /// For a carrier's network, or `-1`. Android 12 and later.
    public var subscriptionId: Int32 = -1

    /// Android 12 and later.
    public var informationElements: [WifiScanResult.InformationElement]?

    /// Whether this is the main connection: `1`, `0`, or `-1` when the caller
    /// may not know. Android 12 and later.
    public var isPrimary: Int32 = 0

    /// `SECURITY_TYPE_*`, or `-1` when not known. Android 12 and later.
    public var securityType: Int32 = -1

    /// Android 13 and later.
    public var isRestricted = false

    /// Android 13 and later.
    public var networkKey: String?

    /// The address of a Wi-Fi 7 multi-link access point. Android 13 and
    /// later.
    public var apMldMacAddress: MacAddress?

    /// Android 13 and later.
    public var apMloLinkId: Int32 = -1

    /// Android 13 and later.
    public var affiliatedMloLinks: [MloLink]?

    /// The access point can negotiate which traffic goes on which link.
    /// Android 14 and later.
    public var supportsTidToLinkMapping = false

    /// Android 15 and later.
    public var vendorData: [OuiKeyedData] = []

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        networkId = try reader.readInt32()
        rssi = try reader.readInt32()
        linkSpeed = try reader.readInt32()
        txLinkSpeed = try reader.readInt32()
        rxLinkSpeed = try reader.readInt32()
        frequency = try reader.readInt32()
        ipAddress = try reader.readBool() ? try reader.readBytes() : nil
        ssid = try reader.readPresent(WifiSsid.self)
        bssid = try reader.readString()
        macAddress = try reader.readString()
        isMetered = try reader.readBool()
        isEphemeral = try reader.readBool()
        isTrusted = try reader.readBool()
        if release >= .android12 {
            isOemPaid = try reader.readBool()
            isOemPrivate = try reader.readBool()
            isCarrierMerged = try reader.readBool()
        }
        score = try reader.readInt32()
        if release >= .android13 { isUsable = try reader.readBool() }
        txSuccess = try reader.readInt64()
        txSuccessPerSecond = try reader.readDouble()
        txRetries = try reader.readInt64()
        txRetriesPerSecond = try reader.readDouble()
        txBad = try reader.readInt64()
        txBadPerSecond = try reader.readDouble()
        rxSuccess = try reader.readInt64()
        rxSuccessPerSecond = try reader.readDouble()
        supplicantState = try SupplicantState(from: &reader)
        isOsuAccessPoint = try reader.readBool()
        requestingPackageName = try reader.readString()
        fqdn = try reader.readString()
        providerFriendlyName = try reader.readString()
        wifiStandard = try reader.readInt32()
        maxSupportedTxLinkSpeed = try reader.readInt32()
        maxSupportedRxLinkSpeed = try reader.readInt32()
        passpointUniqueId = try reader.readString()
        if release >= .android12 {
            subscriptionId = try reader.readInt32()
            informationElements = try reader.readTypedArray(WifiScanResult.InformationElement.self)
            isPrimary = try reader.readInt32()
            securityType = try reader.readInt32()
        }
        if release >= .android13 {
            isRestricted = try reader.readBool()
            networkKey = try reader.readString()
            apMldMacAddress = try reader.readParcelable(MacAddress.self)
            apMloLinkId = try reader.readInt32()
            affiliatedMloLinks = try reader.readTypedArray(MloLink.self)
        }
        if release >= .android14 { supportsTidToLinkMapping = try reader.readBool() }
        if release >= .android15 { vendorData = try reader.readParcelableList(OuiKeyedData.self) ?? [] }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(networkId)
        parcel.append(rssi)
        parcel.append(linkSpeed)
        parcel.append(txLinkSpeed)
        parcel.append(rxLinkSpeed)
        parcel.append(frequency)
        parcel.append(ipAddress != nil)
        if let ipAddress { parcel.append(bytes: ipAddress) }
        try parcel.appendPresent(ssid)
        parcel.appendOptionalString(bssid)
        parcel.appendOptionalString(macAddress)
        parcel.append(isMetered)
        parcel.append(isEphemeral)
        parcel.append(isTrusted)
        if release >= .android12 {
            parcel.append(isOemPaid)
            parcel.append(isOemPrivate)
            parcel.append(isCarrierMerged)
        }
        parcel.append(score)
        if release >= .android13 { parcel.append(isUsable) }
        parcel.append(txSuccess)
        parcel.appendDouble(txSuccessPerSecond)
        parcel.append(txRetries)
        parcel.appendDouble(txRetriesPerSecond)
        parcel.append(txBad)
        parcel.appendDouble(txBadPerSecond)
        parcel.append(rxSuccess)
        parcel.appendDouble(rxSuccessPerSecond)
        try supplicantState.write(to: &parcel)
        parcel.append(isOsuAccessPoint)
        parcel.appendOptionalString(requestingPackageName)
        parcel.appendOptionalString(fqdn)
        parcel.appendOptionalString(providerFriendlyName)
        parcel.append(wifiStandard)
        parcel.append(maxSupportedTxLinkSpeed)
        parcel.append(maxSupportedRxLinkSpeed)
        parcel.appendOptionalString(passpointUniqueId)
        if release >= .android12 {
            parcel.append(subscriptionId)
            try parcel.appendTypedArray(informationElements)
            parcel.append(isPrimary)
            parcel.append(securityType)
        }
        if release >= .android13 {
            parcel.append(isRestricted)
            parcel.appendOptionalString(networkKey)
            try parcel.appendParcelable(apMldMacAddress)
            parcel.append(apMloLinkId)
            try parcel.appendTypedArray(affiliatedMloLinks)
        }
        if release >= .android14 { parcel.append(supportsTidToLinkMapping) }
        if release >= .android15 { try parcel.appendParcelableList(vendorData) }
    }
}

/// `android.net.wifi.SupplicantState`: how far a Wi-Fi connection has come.
/// Written as its name. Java throws on any other, as this does.
public enum SupplicantState: String, BinderParcelable, Hashable, Sendable {
    case disconnected = "DISCONNECTED"
    case interfaceDisabled = "INTERFACE_DISABLED"
    case inactive = "INACTIVE"
    case scanning = "SCANNING"
    case authenticating = "AUTHENTICATING"
    case associating = "ASSOCIATING"
    case associated = "ASSOCIATED"
    case fourWayHandshake = "FOUR_WAY_HANDSHAKE"
    case groupHandshake = "GROUP_HANDSHAKE"
    case completed = "COMPLETED"
    case dormant = "DORMANT"
    case uninitialized = "UNINITIALIZED"
    case invalid = "INVALID"

    public init(from reader: inout Parcel.Reader) throws {
        let name = try reader.readString() ?? "null"
        guard let state = Self(rawValue: name) else {
            throw ParcelableClassError(expected: "android.net.wifi.SupplicantState", actual: name)
        }
        self = state
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(rawValue)
    }
}
