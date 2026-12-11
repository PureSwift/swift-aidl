import Binder

/// `android.net.wifi.ScanResult`: an access point found by a Wi-Fi scan.
///
/// Named `WifiScanResult` here, since Bluetooth's ``BluetoothLeScanResult``
/// has the same Java simple name. Matches `ScanResult.writeToParcel` for
/// ``AndroidRelease/current``:
///
/// | Android | Layout |
/// |---|---|
/// | 11 | the SSID behind a marker, the scalar fields, then information elements as id, extension id, length and byte array; ANQP lines; ANQP elements; radio chains |
/// | 12 | information elements as a typed array of id, extension id and byte array; the interface name at the end |
/// | 13+ | adds the AP MLD MAC address as a parcelable, the MLO link ID, and the affiliated ``MloLink``s as a typed list |
///
/// Java writes a missing venue name, operator name or interface name as an
/// empty string, as this type does.
public struct WifiScanResult: BinderParcelable, Hashable, Sendable {

    /// An information element from the beacon or probe response.
    ///
    /// As a parcelable, it matches `InformationElement.writeToParcel` from
    /// Android 12: the ID, the extension ID, then the bytes as a byte array.
    public struct InformationElement: BinderParcelable, Hashable, Sendable {
        public var id: Int32

        /// The extension ID, for elements with ID `255`.
        public var idExt: Int32
        public var bytes: [UInt8]

        public init(id: Int32, idExt: Int32 = 0, bytes: [UInt8]) {
            self.id = id
            self.idExt = idExt
            self.bytes = bytes
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(id: try reader.readInt32(), idExt: try reader.readInt32(), bytes: try reader.readBytes() ?? [])
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(id)
            parcel.append(idExt)
            parcel.append(bytes: bytes)
        }
    }

    /// A Hotspot 2.0 ANQP element.
    public struct AnqpInformationElement: Hashable, Sendable {
        public var vendorId: Int32
        public var elementId: Int32
        public var payload: [UInt8]

        public init(vendorId: Int32, elementId: Int32, payload: [UInt8]) {
            self.vendorId = vendorId
            self.elementId = elementId
            self.payload = payload
        }
    }

    /// The signal a radio chain received.
    public struct RadioChainInfo: Hashable, Sendable {
        public var id: Int32

        /// In dBm.
        public var level: Int32

        public init(id: Int32, level: Int32) {
            self.id = id
            self.level = level
        }
    }

    public var wifiSsid: WifiSsid?

    /// The SSID as text, quoted when it is UTF-8, as Java's `SSID` field.
    public var ssid: String?
    public var bssid: String?

    /// The Hotspot 2.0 HESSID, `0` for none.
    public var hessid: Int64 = 0
    public var anqpDomainId: Int32 = 0

    /// Such as `[WPA2-PSK-CCMP][ESS]`.
    public var capabilities: String?

    /// In dBm.
    public var level: Int32 = 0

    /// In MHz.
    public var frequency: Int32 = 0

    /// When the access point was seen, in microseconds since boot.
    public var timestamp: Int64 = 0
    public var distanceCm: Int32 = 0
    public var distanceSdCm: Int32 = 0

    /// `CHANNEL_WIDTH_*`.
    public var channelWidth: Int32 = 0
    public var centerFreq0: Int32 = 0
    public var centerFreq1: Int32 = 0

    /// `WIFI_STANDARD_*`.
    public var wifiStandard: Int32 = 0

    /// When the result was last seen, in milliseconds since 1970.
    public var seen: Int64 = 0
    public var untrusted: Bool = false
    public var numUsage: Int32 = 0
    public var venueName: String = ""
    public var operatorFriendlyName: String = ""

    /// `FLAG_*` bits, such as `FLAG_PASSPOINT_NETWORK`.
    public var flags: Int64 = 0
    public var informationElements: [InformationElement] = []
    public var anqpLines: [String?] = []
    public var anqpElements: [AnqpInformationElement] = []
    public var radioChainInfos: [RadioChainInfo] = []

    /// The interface the scan ran on. Android 12 added it.
    public var ifaceName: String = ""

    /// The access point's multi-link device address. Android 13 added it.
    public var apMldMacAddress: MacAddress?

    /// `-1` for none. Android 13 added it.
    public var apMloLinkId: Int32 = -1

    /// Android 13 added it.
    public var affiliatedMloLinks: [MloLink] = []

    public init(wifiSsid: WifiSsid? = nil, ssid: String? = nil, bssid: String? = nil) {
        self.wifiSsid = wifiSsid
        self.ssid = ssid
        self.bssid = bssid
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        wifiSsid = try reader.readInt32() == 1 ? try WifiSsid(from: &reader) : nil
        ssid = try reader.readString()
        bssid = try reader.readString()
        hessid = try reader.readInt64()
        anqpDomainId = try reader.readInt32()
        capabilities = try reader.readString()
        level = try reader.readInt32()
        frequency = try reader.readInt32()
        timestamp = try reader.readInt64()
        distanceCm = try reader.readInt32()
        distanceSdCm = try reader.readInt32()
        channelWidth = try reader.readInt32()
        centerFreq0 = try reader.readInt32()
        centerFreq1 = try reader.readInt32()
        wifiStandard = try reader.readInt32()
        seen = try reader.readInt64()
        untrusted = try reader.readInt32() != 0
        numUsage = try reader.readInt32()
        venueName = try reader.readString() ?? ""
        operatorFriendlyName = try reader.readString() ?? ""
        flags = try reader.readInt64()
        if release >= .android12 {
            informationElements = try reader.readTypedArray(InformationElement.self) ?? []
        } else {
            informationElements = try Self.readCounted(&reader) { reader in
                let id = try reader.readInt32()
                let idExt = try reader.readInt32()
                return InformationElement(id: id, idExt: idExt, bytes: try Self.readSizedBytes(&reader))
            }
        }
        anqpLines = try Self.readCounted(&reader) { try $0.readString() }
        anqpElements = try Self.readCounted(&reader) { reader in
            let vendorId = try reader.readInt32()
            let elementId = try reader.readInt32()
            return AnqpInformationElement(vendorId: vendorId, elementId: elementId, payload: try Self.readSizedBytes(&reader))
        }
        radioChainInfos = try Self.readCounted(&reader) { reader in
            RadioChainInfo(id: try reader.readInt32(), level: try reader.readInt32())
        }
        if release >= .android12 { ifaceName = try reader.readString() ?? "" }
        if release >= .android13 {
            apMldMacAddress = try reader.readParcelable(MacAddress.self)
            apMloLinkId = try reader.readInt32()
            affiliatedMloLinks = try reader.readTypedArray(MloLink.self) ?? []
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        if let wifiSsid {
            parcel.append(Int32(1))
            try wifiSsid.write(to: &parcel)
        } else {
            parcel.append(Int32(0))
        }
        parcel.appendOptionalString(ssid)
        parcel.appendOptionalString(bssid)
        parcel.append(hessid)
        parcel.append(anqpDomainId)
        parcel.appendOptionalString(capabilities)
        parcel.append(level)
        parcel.append(frequency)
        parcel.append(timestamp)
        parcel.append(distanceCm)
        parcel.append(distanceSdCm)
        parcel.append(channelWidth)
        parcel.append(centerFreq0)
        parcel.append(centerFreq1)
        parcel.append(wifiStandard)
        parcel.append(seen)
        parcel.append(Int32(untrusted ? 1 : 0))
        parcel.append(numUsage)
        parcel.append(venueName)
        parcel.append(operatorFriendlyName)
        parcel.append(flags)
        if release >= .android12 {
            try parcel.appendTypedArray(informationElements)
        } else {
            parcel.append(Int32(informationElements.count))
            for element in informationElements {
                parcel.append(element.id)
                parcel.append(element.idExt)
                parcel.append(Int32(element.bytes.count))
                parcel.append(bytes: element.bytes)
            }
        }
        parcel.append(Int32(anqpLines.count))
        for line in anqpLines { parcel.appendOptionalString(line) }
        parcel.append(Int32(anqpElements.count))
        for element in anqpElements {
            parcel.append(element.vendorId)
            parcel.append(element.elementId)
            parcel.append(Int32(element.payload.count))
            parcel.append(bytes: element.payload)
        }
        parcel.append(Int32(radioChainInfos.count))
        for chain in radioChainInfos {
            parcel.append(chain.id)
            parcel.append(chain.level)
        }
        if release >= .android12 { parcel.append(ifaceName) }
        if release >= .android13 {
            try parcel.appendParcelable(apMldMacAddress)
            parcel.append(apMloLinkId)
            try parcel.appendTypedArray(affiliatedMloLinks)
        }
    }

    /// A count, then that many elements; Java reads none for `0` and fails
    /// on a negative count, as this does.
    private static func readCounted<Element>(
        _ reader: inout Parcel.Reader, _ element: (inout Parcel.Reader) throws -> Element
    ) throws -> [Element] {
        let count = try reader.readInt32()
        guard count >= 0 else { throw ParcelError.invalidLength(count) }
        var elements: [Element] = []
        for _ in 0 ..< count { elements.append(try element(&reader)) }
        return elements
    }

    /// A length, then `readByteArray` into a buffer of that length, which
    /// throws unless the array has the same length.
    private static func readSizedBytes(_ reader: inout Parcel.Reader) throws -> [UInt8] {
        let count = try reader.readInt32()
        guard let bytes = try reader.readBytes(), bytes.count == count else { throw ParcelError.invalidLength(count) }
        return bytes
    }
}
