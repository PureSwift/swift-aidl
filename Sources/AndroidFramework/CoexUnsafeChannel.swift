import Binder

/// `android.net.wifi.CoexUnsafeChannel`: a Wi-Fi channel that would interfere
/// with the cellular radio. Added in Android 12.
///
/// Matches `CoexUnsafeChannel.writeToParcel`, unchanged from Android 12
/// through 16: the band, channel and power cap as `int32`s.
public struct CoexUnsafeChannel: BinderParcelable, Hashable, Sendable {

    /// `WifiScanner.WIFI_BAND_*`, such as `WIFI_BAND_24_GHZ` (`1`).
    public var band: Int32
    public var channel: Int32

    /// The most power to use on the channel, or `POWER_CAP_NONE`
    /// (`Int32.max`).
    public var powerCapDbm: Int32

    public init(band: Int32, channel: Int32, powerCapDbm: Int32 = .max) {
        self.band = band
        self.channel = channel
        self.powerCapDbm = powerCapDbm
    }

    public init(from reader: inout Parcel.Reader) throws {
        band = try reader.readInt32()
        channel = try reader.readInt32()
        powerCapDbm = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(band)
        parcel.append(channel)
        parcel.append(powerCapDbm)
    }
}
