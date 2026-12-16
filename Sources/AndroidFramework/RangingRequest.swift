import Binder

/// `android.net.wifi.rtt.RangingRequest`: which Wi-Fi devices to measure the
/// distance to.
///
/// Matches `RangingRequest.writeToParcel` for ``AndroidRelease/current``.
public struct RangingRequest: BinderParcelable, Equatable, Sendable {

    public var peers: [ResponderConfig]

    /// How many measurements to make of each. Android 12 and later.
    public var burstSize: Int32 = 8

    /// `SECURITY_MODE_*`. Android 16 and later.
    public var securityMode: Int32 = 0

    /// Android 15 and later.
    public var vendorData: [OuiKeyedData] = []

    public init(peers: [ResponderConfig]) {
        self.peers = peers
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        peers = try reader.readParcelableList(ResponderConfig.self) ?? []
        if release >= .android12 { burstSize = try reader.readInt32() }
        if release >= .android16 { securityMode = try reader.readInt32() }
        if release >= .android15 { vendorData = try reader.readParcelableList(OuiKeyedData.self) ?? [] }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try parcel.appendParcelableList(peers)
        if release >= .android12 { parcel.append(burstSize) }
        if release >= .android16 { parcel.append(securityMode) }
        if release >= .android15 { try parcel.appendParcelableList(vendorData) }
    }
}

/// `android.net.wifi.rtt.ResponderConfig`: a device to measure the distance
/// to.
///
/// Matches `ResponderConfig.writeToParcel` for ``AndroidRelease/current``.
public struct ResponderConfig: JavaParcelable, Hashable {

    public static var javaClassName: String { "android.net.wifi.rtt.ResponderConfig" }

    public var macAddress: MacAddress?

    /// A Wi-Fi Aware peer, instead of an address.
    public var peerHandle: Int32?

    /// `RESPONDER_*`.
    public var responderType: Int32 = 0

    /// Two-sided ranging.
    public var supports80211mc = false

    /// Android 15 and later.
    public var supports80211azNtb = false

    /// `CHANNEL_WIDTH_*`.
    public var channelWidth: Int32 = 0

    /// In MHz, as are the center frequencies.
    public var frequency: Int32 = 0

    public var centerFrequency0: Int32 = 0
    public var centerFrequency1: Int32 = 0

    /// `PREAMBLE_*`.
    public var preamble: Int32 = 0

    /// The least and most time between measurements. Android 15 and later.
    public var ntbMinMeasurementMicros: Int64 = 250_000

    /// Android 15 and later.
    public var ntbMaxMeasurementMicros: Int64 = 15_000_000

    /// Android 16 and later.
    public var secureRangingConfig: SecureRangingConfig?

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        macAddress = try reader.readPresent(MacAddress.self)
        peerHandle = try reader.readBool() ? try reader.readInt32() : nil
        responderType = try reader.readInt32()
        supports80211mc = try reader.readBool()
        if release >= .android15 { supports80211azNtb = try reader.readBool() }
        channelWidth = try reader.readInt32()
        frequency = try reader.readInt32()
        centerFrequency0 = try reader.readInt32()
        centerFrequency1 = try reader.readInt32()
        preamble = try reader.readInt32()
        if release >= .android15 {
            ntbMinMeasurementMicros = try reader.readInt64()
            ntbMaxMeasurementMicros = try reader.readInt64()
        }
        if release >= .android16 { secureRangingConfig = try reader.readParcelable(SecureRangingConfig.self) }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try parcel.appendPresent(macAddress)
        parcel.append(peerHandle != nil)
        if let peerHandle { parcel.append(peerHandle) }
        parcel.append(responderType)
        parcel.append(supports80211mc)
        if release >= .android15 { parcel.append(supports80211azNtb) }
        parcel.append(channelWidth)
        parcel.append(frequency)
        parcel.append(centerFrequency0)
        parcel.append(centerFrequency1)
        parcel.append(preamble)
        if release >= .android15 {
            parcel.append(ntbMinMeasurementMicros)
            parcel.append(ntbMaxMeasurementMicros)
        }
        if release >= .android16 { try parcel.appendParcelable(secureRangingConfig) }
    }
}

/// `android.net.wifi.rtt.SecureRangingConfig`: how to keep ranging from being
/// tampered with. Android 16 and later.
public struct SecureRangingConfig: JavaParcelable, Hashable {

    public static var javaClassName: String { "android.net.wifi.rtt.SecureRangingConfig" }

    public var isSecureHeLtfEnabled = true
    public var isRangingFrameProtectionEnabled = true
    public var pasnConfig: PasnConfig?

    public init(pasnConfig: PasnConfig?) {
        self.pasnConfig = pasnConfig
    }

    public init(from reader: inout Parcel.Reader) throws {
        isSecureHeLtfEnabled = try reader.readBool()
        isRangingFrameProtectionEnabled = try reader.readBool()
        pasnConfig = try reader.readParcelable(PasnConfig.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(isSecureHeLtfEnabled)
        parcel.append(isRangingFrameProtectionEnabled)
        try parcel.appendParcelable(pasnConfig)
    }
}

/// `android.net.wifi.rtt.PasnConfig`: how to authenticate before associating.
/// Android 16 and later.
public struct PasnConfig: JavaParcelable, Hashable {

    public static var javaClassName: String { "android.net.wifi.rtt.PasnConfig" }

    /// `AKM_*` bits.
    public var baseAkms: Int32 = 0

    /// `CIPHER_*` bits.
    public var ciphers: Int32 = 0

    public var password: String?
    public var ssid: WifiSsid?

    /// From an access point that was too busy.
    public var comebackCookie: [UInt8]?

    public init(baseAkms: Int32 = 0, ciphers: Int32 = 0) {
        self.baseAkms = baseAkms
        self.ciphers = ciphers
    }

    public init(from reader: inout Parcel.Reader) throws {
        baseAkms = try reader.readInt32()
        ciphers = try reader.readInt32()
        password = try reader.readString()
        ssid = try reader.readParcelable(WifiSsid.self)
        comebackCookie = try reader.readBytes()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(baseAkms)
        parcel.append(ciphers)
        parcel.appendOptionalString(password)
        try parcel.appendParcelable(ssid)
        parcel.appendByteArray(comebackCookie)
    }
}
