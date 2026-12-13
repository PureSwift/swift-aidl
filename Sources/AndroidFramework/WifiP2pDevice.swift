import Binder

/// `android.net.wifi.p2p.WifiP2pDevice`: a Wi-Fi Direct peer.
///
/// Matches `WifiP2pDevice.writeToParcel` for ``AndroidRelease/current``
/// (in the Wi-Fi module from Android 12):
///
/// | Android | Layout |
/// |---|---|
/// | 11–12 | the name and address as strings, the primary and secondary device types as strings, the WPS config methods, device capability, group capability and status as `int32`s, then `1` and the ``WifiP2pWfdInfo``, or `0` |
/// | 13–14 | adds the vendor information elements as a typed list |
/// | 15 | adds the interface MAC address as `writeParcelable` writes it and the IP address after the address, then the vendor data as a list at the end |
/// | 16 | adds the pairing bootstrapping methods at the end |
///
/// The IP address is `1` then its bytes as a byte array, or `0`. Java gives
/// up on a device whose IP address is not 4 or 16 bytes, leaving the rest
/// of the parcel unread; this type throws instead.
public struct WifiP2pDevice: BinderParcelable, Equatable, Sendable {

    /// `WifiP2pDevice.UNAVAILABLE`, the status of a device not yet found.
    public static let unavailable: Int32 = 4

    public var deviceName: String?
    public var deviceAddress: String?

    /// The MAC address of the peer's P2P interface. Not written before
    /// Android 15.
    public var interfaceMacAddress: MacAddress?

    /// The peer's IPv4 or IPv6 address, 4 or 16 bytes, in network order. Not
    /// written before Android 15.
    public var ipAddress: [UInt8]?

    public var primaryDeviceType: String?
    public var secondaryDeviceType: String?
    public var wpsConfigMethodsSupported: Int32
    public var deviceCapability: Int32
    public var groupCapability: Int32

    /// `CONNECTED`, `INVITED`, `FAILED`, `AVAILABLE` or `UNAVAILABLE`.
    public var status: Int32

    public var wfdInfo: WifiP2pWfdInfo?

    /// Vendor-specific information elements. Not written before Android 13.
    public var vendorElements: [WifiScanResult.InformationElement]

    /// Vendor data. Not written before Android 15.
    public var vendorData: [OuiKeyedData]

    /// The pairing bootstrapping methods the peer supports. Not written
    /// before Android 16.
    public var pairingBootstrappingMethods: Int32

    public init(
        deviceName: String? = "", deviceAddress: String? = "", interfaceMacAddress: MacAddress? = nil,
        ipAddress: [UInt8]? = nil, primaryDeviceType: String? = nil, secondaryDeviceType: String? = nil,
        wpsConfigMethodsSupported: Int32 = 0, deviceCapability: Int32 = 0, groupCapability: Int32 = 0,
        status: Int32 = WifiP2pDevice.unavailable, wfdInfo: WifiP2pWfdInfo? = nil,
        vendorElements: [WifiScanResult.InformationElement] = [], vendorData: [OuiKeyedData] = [],
        pairingBootstrappingMethods: Int32 = 0
    ) {
        self.deviceName = deviceName
        self.deviceAddress = deviceAddress
        self.interfaceMacAddress = interfaceMacAddress
        self.ipAddress = ipAddress
        self.primaryDeviceType = primaryDeviceType
        self.secondaryDeviceType = secondaryDeviceType
        self.wpsConfigMethodsSupported = wpsConfigMethodsSupported
        self.deviceCapability = deviceCapability
        self.groupCapability = groupCapability
        self.status = status
        self.wfdInfo = wfdInfo
        self.vendorElements = vendorElements
        self.vendorData = vendorData
        self.pairingBootstrappingMethods = pairingBootstrappingMethods
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(deviceName: try reader.readString(), deviceAddress: try reader.readString())
        if release >= .android15 {
            interfaceMacAddress = try reader.readParcelable(MacAddress.self)
            if try reader.readInt32() == 1 {
                let address = try reader.readBytes()
                guard let address, [4, 16].contains(address.count) else {
                    throw WifiP2pDeviceError.invalidIPAddressLength(address?.count ?? -1)
                }
                ipAddress = address
            }
        }
        primaryDeviceType = try reader.readString()
        secondaryDeviceType = try reader.readString()
        wpsConfigMethodsSupported = try reader.readInt32()
        deviceCapability = try reader.readInt32()
        groupCapability = try reader.readInt32()
        status = try reader.readInt32()
        if try reader.readInt32() == 1 { wfdInfo = try WifiP2pWfdInfo(from: &reader) }
        guard release >= .android13 else { return }
        vendorElements = try reader.readTypedArray(WifiScanResult.InformationElement.self) ?? []
        guard release >= .android15 else { return }
        vendorData = try reader.readParcelableList(OuiKeyedData.self) ?? []
        if release >= .android16 { pairingBootstrappingMethods = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendOptionalString(deviceName)
        parcel.appendOptionalString(deviceAddress)
        if release >= .android15 {
            try parcel.appendParcelable(interfaceMacAddress)
            if let ipAddress {
                guard [4, 16].contains(ipAddress.count) else {
                    throw WifiP2pDeviceError.invalidIPAddressLength(ipAddress.count)
                }
                parcel.append(Int32(1))
                parcel.append(bytes: ipAddress)
            } else {
                parcel.append(Int32(0))
            }
        }
        parcel.appendOptionalString(primaryDeviceType)
        parcel.appendOptionalString(secondaryDeviceType)
        parcel.append(wpsConfigMethodsSupported)
        parcel.append(deviceCapability)
        parcel.append(groupCapability)
        parcel.append(status)
        if let wfdInfo {
            parcel.append(Int32(1))
            try wfdInfo.write(to: &parcel)
        } else {
            parcel.append(Int32(0))
        }
        guard release >= .android13 else { return }
        try parcel.appendTypedArray(vendorElements)
        guard release >= .android15 else { return }
        try parcel.appendParcelableList(vendorData)
        if release >= .android16 { parcel.append(pairingBootstrappingMethods) }
    }
}

/// A ``WifiP2pDevice`` that cannot be read or written.
public enum WifiP2pDeviceError: Error, Equatable, Sendable {
    /// An IP address that is not 4 or 16 bytes; `-1` for a null one.
    case invalidIPAddressLength(Int)
}
