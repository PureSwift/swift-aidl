import Binder

/// `android.net.wifi.SoftApConfiguration`: the settings of a Wi-Fi hotspot.
///
/// Matches `SoftApConfiguration.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Changes |
/// |---|---|
/// | 11 | SSID, BSSID, passphrase, hidden, band, channel, security type, client limit, auto shutdown and its timeout, client control, blocked and allowed clients |
/// | 12 | the band and channel become a map of bands to channels; adds MAC randomization, bridged-mode opportunistic shutdown, 802.11ax, and whether the user made it |
/// | 13 | the SSID becomes a ``WifiSsid`` parcelable; adds 802.11be, the bridged shutdown timeout, vendor elements, the persistent randomized MAC, allowed ACS channels per band, and the maximum channel bandwidth |
/// | 15 | adds vendor data |
/// | 16 | adds client isolation |
public struct SoftApConfiguration: BinderParcelable, Equatable, Sendable {

    /// Sent as text before Android 13, which loses bytes that are not UTF-8.
    public var ssid: WifiSsid?
    public var bssid: MacAddress?
    public var passphrase: String?
    public var isHiddenSsid: Bool = false

    /// Channels by band (`BAND_*` bits), `0` letting the system choose.
    /// Android 11 has one band, and writing more there throws.
    public var channels: [Int32: Int32] = [1: 0]

    /// `SECURITY_TYPE_*`.
    public var securityType: Int32 = 0

    /// `0` for the device's maximum.
    public var maxNumberOfClients: Int32 = 0
    public var isAutoShutdownEnabled: Bool = true

    /// In milliseconds; `0` before Android 13, and `-1` since, for the default.
    public var shutdownTimeoutMillis: Int64 = 0
    public var isClientControlByUserEnabled: Bool = false
    public var blockedClients: [MacAddress] = []
    public var allowedClients: [MacAddress] = []

    /// `RANDOMIZATION_*`. Android 12 added it, as it did the next three.
    public var macRandomizationSetting: Int32 = 1
    public var isBridgedModeOpportunisticShutdownEnabled: Bool = true
    public var isIeee80211axEnabled: Bool = true
    public var isUserConfiguration: Bool = true

    /// Android 13 added it, as it did the fields up to ``maxChannelBandwidth``.
    public var isIeee80211beEnabled: Bool = true
    public var bridgedModeOpportunisticShutdownTimeoutMillis: Int64 = -1
    public var vendorElements: [WifiScanResult.InformationElement] = []
    public var persistentRandomizedMacAddress: MacAddress?
    public var allowedAcsChannels2g: Set<Int32> = []
    public var allowedAcsChannels5g: Set<Int32> = []
    public var allowedAcsChannels6g: Set<Int32> = []

    /// `SoftApInfo.CHANNEL_WIDTH_*`.
    public var maxChannelBandwidth: Int32 = 0

    /// Android 15 added it.
    public var vendorData: [OuiKeyedData] = []

    /// Whether clients are kept from reaching each other. Android 16 added it.
    public var isClientIsolationEnabled: Bool = false

    public init(ssid: WifiSsid? = nil, passphrase: String? = nil, securityType: Int32 = 0) {
        self.ssid = ssid
        self.passphrase = passphrase
        self.securityType = securityType
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        if release >= .android13 {
            ssid = try reader.readParcelable(WifiSsid.self)
        } else {
            ssid = try reader.readString().map(WifiSsid.init)
        }
        bssid = try reader.readParcelable(MacAddress.self)
        passphrase = try reader.readString()
        isHiddenSsid = try reader.readBool()
        if release >= .android12 {
            // `readSparseIntArray`: a negative count is empty.
            channels = [:]
            for _ in 0 ..< max(try reader.readInt32(), 0) {
                let band = try reader.readInt32()
                channels[band] = try reader.readInt32()
            }
        } else {
            let band = try reader.readInt32()
            channels = [band: try reader.readInt32()]
        }
        securityType = try reader.readInt32()
        maxNumberOfClients = try reader.readInt32()
        isAutoShutdownEnabled = try reader.readBool()
        shutdownTimeoutMillis = try reader.readInt64()
        isClientControlByUserEnabled = try reader.readBool()
        blockedClients = try reader.readTypedArray(MacAddress.self) ?? []
        allowedClients = try reader.readTypedArray(MacAddress.self) ?? []
        guard release >= .android12 else { return }
        macRandomizationSetting = try reader.readInt32()
        isBridgedModeOpportunisticShutdownEnabled = try reader.readBool()
        isIeee80211axEnabled = try reader.readBool()
        if release >= .android13 { isIeee80211beEnabled = try reader.readBool() }
        isUserConfiguration = try reader.readBool()
        guard release >= .android13 else { return }
        bridgedModeOpportunisticShutdownTimeoutMillis = try reader.readInt64()
        vendorElements = try reader.readTypedArray(WifiScanResult.InformationElement.self) ?? []
        persistentRandomizedMacAddress = try reader.readParcelable(MacAddress.self)
        allowedAcsChannels2g = try Self.readIntSet(&reader)
        allowedAcsChannels5g = try Self.readIntSet(&reader)
        allowedAcsChannels6g = try Self.readIntSet(&reader)
        maxChannelBandwidth = try reader.readInt32()
        if release >= .android15 {
            // `readList` of `OuiKeyedData`, each a `writeValue` parcelable.
            vendorData = try (reader.readArray { try Bundle.Value(from: &$0) } ?? []).compactMap { value in
                if case .null = value { return nil }
                guard let data = try value.parcelable(as: OuiKeyedData.self) else {
                    throw ParcelableClassError(expected: OuiKeyedData.javaClassName, actual: "\(value)")
                }
                return data
            }
        }
        if release >= .android16 { isClientIsolationEnabled = try reader.readBool() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        if release >= .android13 {
            try parcel.appendParcelable(ssid)
        } else {
            parcel.appendOptionalString(ssid.map { String(decoding: $0.bytes, as: UTF8.self) })
        }
        try parcel.appendParcelable(bssid)
        parcel.appendOptionalString(passphrase)
        parcel.append(isHiddenSsid)
        if release >= .android12 {
            parcel.append(Int32(channels.count))
            for (band, channel) in channels.sorted(by: { $0.key < $1.key }) {
                parcel.append(band)
                parcel.append(channel)
            }
        } else {
            guard channels.count <= 1 else { throw SoftApConfigurationError.multipleBands(channels.count) }
            let (band, channel) = channels.first ?? (1, 0)
            parcel.append(band)
            parcel.append(channel)
        }
        parcel.append(securityType)
        parcel.append(maxNumberOfClients)
        parcel.append(isAutoShutdownEnabled)
        parcel.append(shutdownTimeoutMillis)
        parcel.append(isClientControlByUserEnabled)
        try parcel.appendTypedArray(blockedClients)
        try parcel.appendTypedArray(allowedClients)
        guard release >= .android12 else { return }
        parcel.append(macRandomizationSetting)
        parcel.append(isBridgedModeOpportunisticShutdownEnabled)
        parcel.append(isIeee80211axEnabled)
        if release >= .android13 { parcel.append(isIeee80211beEnabled) }
        parcel.append(isUserConfiguration)
        guard release >= .android13 else { return }
        parcel.append(bridgedModeOpportunisticShutdownTimeoutMillis)
        try parcel.appendTypedArray(vendorElements)
        try parcel.appendParcelable(persistentRandomizedMacAddress)
        Self.writeIntSet(allowedAcsChannels2g, to: &parcel)
        Self.writeIntSet(allowedAcsChannels5g, to: &parcel)
        Self.writeIntSet(allowedAcsChannels6g, to: &parcel)
        parcel.append(maxChannelBandwidth)
        if release >= .android15 {
            parcel.append(Int32(vendorData.count))
            for data in vendorData { try Bundle.Value(parcelable: data).write(to: &parcel) }
        }
        if release >= .android16 { parcel.append(isClientIsolationEnabled) }
    }

    /// `writeHashSetInt`: `-1` for an empty set, else a count and the values,
    /// sorted here where Java writes `HashSet` order.
    private static func writeIntSet(_ set: Set<Int32>, to parcel: inout Parcel) {
        guard !set.isEmpty else {
            parcel.append(Int32(-1))
            return
        }
        parcel.append(Int32(set.count))
        for value in set.sorted() { parcel.append(value) }
    }

    /// `readHashSetInt`: a negative count is empty.
    private static func readIntSet(_ reader: inout Parcel.Reader) throws -> Set<Int32> {
        var set = Set<Int32>()
        for _ in 0 ..< max(try reader.readInt32(), 0) { set.insert(try reader.readInt32()) }
        return set
    }
}

/// Errors writing a ``SoftApConfiguration``.
public enum SoftApConfigurationError: Error, Equatable, Sendable {

    /// Android 11 has one band and channel, but the configuration has this
    /// many.
    case multipleBands(Int)
}
