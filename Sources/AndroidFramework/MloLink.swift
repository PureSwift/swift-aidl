import Binder

/// `android.net.wifi.MloLink`: one link of a Wi-Fi 7 multi-link connection.
/// Android 13 added it.
///
/// Matches `MloLink.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Layout |
/// |---|---|
/// | 13 | band, channel, link ID, state, then the AP and station MAC addresses as parcelables |
/// | 14 | adds the RSSI and receive and transmit link speeds before the addresses |
/// | 15+ | adds four packet rates as `double`s and four packet counts as `int64`s at the end |
public struct MloLink: BinderParcelable, Hashable, Sendable {

    /// `WifiScanner.WIFI_BAND_*`.
    public var band: Int32
    public var channel: Int32
    public var linkId: Int32

    /// `MLO_LINK_STATE_*`.
    public var state: Int32

    /// In dBm. Android 14 added it.
    public var rssi: Int32 = -127

    /// In Mbps, `-1` when unknown. Android 14 added it.
    public var rxLinkSpeed: Int32 = -1

    /// In Mbps, `-1` when unknown. Android 14 added it.
    public var txLinkSpeed: Int32 = -1

    public var apMacAddress: MacAddress?
    public var staMacAddress: MacAddress?

    /// Android 15 added the packet rates and counts.
    public var lostTxPacketsPerSecond: Double = 0
    public var successfulTxPacketsPerSecond: Double = 0
    public var successfulRxPacketsPerSecond: Double = 0
    public var retriedTxPacketsPerSecond: Double = 0
    public var txBad: Int64 = 0
    public var txRetries: Int64 = 0
    public var txSuccess: Int64 = 0
    public var rxSuccess: Int64 = 0

    public init(band: Int32 = 0, channel: Int32 = 0, linkId: Int32 = -1, state: Int32 = 0) {
        self.band = band
        self.channel = channel
        self.linkId = linkId
        self.state = state
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(
            band: try reader.readInt32(), channel: try reader.readInt32(),
            linkId: try reader.readInt32(), state: try reader.readInt32()
        )
        if release >= .android14 {
            rssi = try reader.readInt32()
            rxLinkSpeed = try reader.readInt32()
            txLinkSpeed = try reader.readInt32()
        }
        apMacAddress = try reader.readParcelable(MacAddress.self)
        staMacAddress = try reader.readParcelable(MacAddress.self)
        if release >= .android15 {
            lostTxPacketsPerSecond = try reader.readDouble()
            successfulTxPacketsPerSecond = try reader.readDouble()
            successfulRxPacketsPerSecond = try reader.readDouble()
            retriedTxPacketsPerSecond = try reader.readDouble()
            txBad = try reader.readInt64()
            txRetries = try reader.readInt64()
            txSuccess = try reader.readInt64()
            rxSuccess = try reader.readInt64()
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(band)
        parcel.append(channel)
        parcel.append(linkId)
        parcel.append(state)
        if release >= .android14 {
            parcel.append(rssi)
            parcel.append(rxLinkSpeed)
            parcel.append(txLinkSpeed)
        }
        try parcel.appendParcelable(apMacAddress)
        try parcel.appendParcelable(staMacAddress)
        if release >= .android15 {
            parcel.appendDouble(lostTxPacketsPerSecond)
            parcel.appendDouble(successfulTxPacketsPerSecond)
            parcel.appendDouble(successfulRxPacketsPerSecond)
            parcel.appendDouble(retriedTxPacketsPerSecond)
            parcel.append(txBad)
            parcel.append(txRetries)
            parcel.append(txSuccess)
            parcel.append(rxSuccess)
        }
    }
}
