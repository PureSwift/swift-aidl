import Binder

/// `android.net.wifi.WifiAvailableChannel`: a Wi-Fi channel, and what it can
/// be used for.
///
/// Matches `WifiAvailableChannel.writeToParcel` for
/// ``AndroidRelease/current``, from Android 12, which added it.
public struct WifiAvailableChannel: BinderParcelable, Hashable, Sendable {

    /// In MHz.
    public var frequency: Int32

    /// `OP_MODE_*` bits.
    public var operatingModes: Int32

    /// `ScanResult.CHANNEL_WIDTH_*`. Android 15 and later.
    public var channelWidth: Int32 = 0

    public init(frequency: Int32, operatingModes: Int32, channelWidth: Int32 = 0) {
        self.frequency = frequency
        self.operatingModes = operatingModes
        self.channelWidth = channelWidth
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        frequency = try reader.readInt32()
        operatingModes = try reader.readInt32()
        if release >= .android15 { channelWidth = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(frequency)
        parcel.append(operatingModes)
        if release >= .android15 { parcel.append(channelWidth) }
    }
}
