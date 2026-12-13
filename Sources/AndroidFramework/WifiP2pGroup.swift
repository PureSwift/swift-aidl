import Binder

/// `android.net.wifi.p2p.WifiP2pGroup`: a Wi-Fi Direct group.
///
/// Matches `WifiP2pGroup.writeToParcel` for ``AndroidRelease/current`` (in
/// the Wi-Fi module from Android 12): the network name, the owner as
/// `writeParcelable` writes a ``WifiP2pDevice``, whether this device owns the
/// group (`1` when it does), a count then each client the same way, the
/// passphrase and interface name, the network ID, from Android 16 the
/// security type, the frequency, then, from Android 15, the vendor data as a
/// list.
///
/// The Android 16 security type depends on the `wifi_direct_r2` flag, which
/// is enabled in the Android 16 release configuration.
public struct WifiP2pGroup: BinderParcelable, Equatable, Sendable {

    /// `NETWORK_ID_TEMPORARY`.
    public static let temporaryNetworkId: Int32 = -1

    /// `NETWORK_ID_PERSISTENT`.
    public static let persistentNetworkId: Int32 = -2

    public var networkName: String?
    public var owner: WifiP2pDevice?
    public var isGroupOwner: Bool
    public var clients: [WifiP2pDevice]
    public var passphrase: String?
    public var interfaceName: String?
    public var networkId: Int32

    /// `SECURITY_TYPE_*`. Not written before Android 16.
    public var securityType: Int32

    /// The operating frequency, in MHz.
    public var frequency: Int32

    /// Vendor data. Not written before Android 15.
    public var vendorData: [OuiKeyedData]

    public init(
        networkName: String? = nil, owner: WifiP2pDevice? = nil, isGroupOwner: Bool = false,
        clients: [WifiP2pDevice] = [], passphrase: String? = nil, interfaceName: String? = nil,
        networkId: Int32 = WifiP2pGroup.temporaryNetworkId, securityType: Int32 = 0, frequency: Int32 = 0,
        vendorData: [OuiKeyedData] = []
    ) {
        self.networkName = networkName
        self.owner = owner
        self.isGroupOwner = isGroupOwner
        self.clients = clients
        self.passphrase = passphrase
        self.interfaceName = interfaceName
        self.networkId = networkId
        self.securityType = securityType
        self.frequency = frequency
        self.vendorData = vendorData
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(networkName: try reader.readString(), owner: try reader.readParcelable(WifiP2pDevice.self))
        isGroupOwner = try reader.readInt32() == 1
        let count = try reader.readInt32()
        // Java adds only the clients that are present, and none for a
        // negative count. Grown one at a time; a short parcel runs out first.
        for _ in 0 ..< max(count, 0) {
            if let client = try reader.readParcelable(WifiP2pDevice.self) { clients.append(client) }
        }
        passphrase = try reader.readString()
        interfaceName = try reader.readString()
        networkId = try reader.readInt32()
        if release >= .android16 { securityType = try reader.readInt32() }
        frequency = try reader.readInt32()
        if release >= .android15 { vendorData = try reader.readParcelableList(OuiKeyedData.self) ?? [] }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendOptionalString(networkName)
        try parcel.appendParcelable(owner)
        parcel.append(Int32(isGroupOwner ? 1 : 0))
        parcel.append(Int32(clients.count))
        for client in clients { try parcel.appendParcelable(client) }
        parcel.appendOptionalString(passphrase)
        parcel.appendOptionalString(interfaceName)
        parcel.append(networkId)
        if release >= .android16 { parcel.append(securityType) }
        parcel.append(frequency)
        if release >= .android15 { try parcel.appendParcelableList(vendorData) }
    }
}
