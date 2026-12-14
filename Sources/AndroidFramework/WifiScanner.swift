import Binder

/// A namespace for types nested in `android.net.wifi.WifiScanner`.
public enum WifiScanner {}

extension WifiScanner {

    /// `android.net.wifi.WifiScanner.ScanSettings`: what a Wi-Fi scan
    /// covers and how it reports.
    ///
    /// Matches `ScanSettings.writeToParcel` for ``AndroidRelease/current``:
    /// the band, period, report events, BSSIDs per scan, scans to cache,
    /// maximum period and step count as `int32`s, whether it is a PNO scan,
    /// the type, whether to ignore location settings and to hide from app
    /// ops, from Android 12 the RNR setting and whether to scan 6 GHz PSC
    /// channels, the channels as a count followed by each frequency, dwell
    /// time and passive flag, the hidden networks as a count followed by
    /// each SSID string, then, from Android 14, the vendor information
    /// elements as a typed list. Flags are `int32`s.
    public struct ScanSettings: BinderParcelable, Hashable, Sendable {

        /// A channel to scan.
        public struct ChannelSpec: Hashable, Sendable {

            /// MHz.
            public var frequency: Int32
            public var dwellTimeMs: Int32
            public var isPassive: Bool

            public init(frequency: Int32, dwellTimeMs: Int32 = 0, isPassive: Bool = false) {
                self.frequency = frequency
                self.dwellTimeMs = dwellTimeMs
                self.isPassive = isPassive
            }
        }

        /// `WifiScanner.WIFI_BAND_*` bits, such as `WIFI_BAND_BOTH` (`3`);
        /// `0` to scan ``channels``.
        public var band: Int32
        public var periodInMs: Int32

        /// `REPORT_EVENT_*` bits.
        public var reportEvents: Int32
        public var numBssidsPerScan: Int32
        public var maxScansToCache: Int32
        public var maxPeriodInMs: Int32
        public var stepCount: Int32
        public var isPnoScan: Bool

        /// `SCAN_TYPE_*`: `0` low latency, `1` low power, `2` high accuracy.
        public var type: Int32
        public var ignoreLocationSettings: Bool
        public var hideFromAppOps: Bool

        /// `WIFI_RNR_*`. Not written before Android 12.
        public var rnrSetting: Int32

        /// Not written before Android 12.
        public var enable6GhzPsc: Bool

        /// Written as none when empty, which is how Java writes `null`.
        public var channels: [ChannelSpec]

        /// The SSIDs of hidden networks to probe for.
        public var hiddenNetworks: [String?]

        /// Not written before Android 14.
        public var vendorIes: [WifiScanResult.InformationElement]

        public init(
            band: Int32 = 0, periodInMs: Int32 = 0, reportEvents: Int32 = 0, numBssidsPerScan: Int32 = 0,
            maxScansToCache: Int32 = 0, maxPeriodInMs: Int32 = 0, stepCount: Int32 = 0, isPnoScan: Bool = false,
            type: Int32 = 0, ignoreLocationSettings: Bool = false, hideFromAppOps: Bool = false,
            rnrSetting: Int32 = 0, enable6GhzPsc: Bool = false, channels: [ChannelSpec] = [],
            hiddenNetworks: [String?] = [], vendorIes: [WifiScanResult.InformationElement] = []
        ) {
            self.band = band
            self.periodInMs = periodInMs
            self.reportEvents = reportEvents
            self.numBssidsPerScan = numBssidsPerScan
            self.maxScansToCache = maxScansToCache
            self.maxPeriodInMs = maxPeriodInMs
            self.stepCount = stepCount
            self.isPnoScan = isPnoScan
            self.type = type
            self.ignoreLocationSettings = ignoreLocationSettings
            self.hideFromAppOps = hideFromAppOps
            self.rnrSetting = rnrSetting
            self.enable6GhzPsc = enable6GhzPsc
            self.channels = channels
            self.hiddenNetworks = hiddenNetworks
            self.vendorIes = vendorIes
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            self.init(
                band: try reader.readInt32(), periodInMs: try reader.readInt32(), reportEvents: try reader.readInt32(),
                numBssidsPerScan: try reader.readInt32(), maxScansToCache: try reader.readInt32(),
                maxPeriodInMs: try reader.readInt32(), stepCount: try reader.readInt32(),
                isPnoScan: try reader.readInt32() == 1, type: try reader.readInt32(),
                ignoreLocationSettings: try reader.readInt32() == 1, hideFromAppOps: try reader.readInt32() == 1
            )
            if release >= .android12 {
                rnrSetting = try reader.readInt32()
                enable6GhzPsc = try reader.readBool()
            }
            let channelCount = try reader.readInt32()
            guard channelCount >= 0 else { throw ParcelError.invalidLength(channelCount) }
            channels = try (0..<channelCount).map { _ in
                ChannelSpec(
                    frequency: try reader.readInt32(), dwellTimeMs: try reader.readInt32(),
                    isPassive: try reader.readInt32() == 1
                )
            }
            let networkCount = try reader.readInt32()
            guard networkCount >= 0 else { throw ParcelError.invalidLength(networkCount) }
            hiddenNetworks = try (0..<networkCount).map { _ in try reader.readString() }
            if release >= .android14 {
                vendorIes = try reader.readTypedArray(WifiScanResult.InformationElement.self) ?? []
            }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            for value in [band, periodInMs, reportEvents, numBssidsPerScan, maxScansToCache, maxPeriodInMs, stepCount] {
                parcel.append(value)
            }
            parcel.append(Int32(isPnoScan ? 1 : 0))
            parcel.append(type)
            parcel.append(Int32(ignoreLocationSettings ? 1 : 0))
            parcel.append(Int32(hideFromAppOps ? 1 : 0))
            if release >= .android12 {
                parcel.append(rnrSetting)
                parcel.append(enable6GhzPsc)
            }
            parcel.append(Int32(channels.count))
            for channel in channels {
                parcel.append(channel.frequency)
                parcel.append(channel.dwellTimeMs)
                parcel.append(Int32(channel.isPassive ? 1 : 0))
            }
            parcel.append(Int32(hiddenNetworks.count))
            for ssid in hiddenNetworks { parcel.appendOptionalString(ssid) }
            if release >= .android14 { try parcel.appendTypedArray(vendorIes) }
        }
    }
}
