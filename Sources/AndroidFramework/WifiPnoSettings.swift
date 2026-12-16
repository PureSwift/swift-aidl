import Binder

extension WifiScanner {

    /// `WifiScanner.PnoSettings`: the saved networks to look for while the
    /// device sleeps.
    ///
    /// Matches `PnoSettings.writeToParcel` for ``AndroidRelease/current``.
    /// Android 14 adds ``scanIterations`` and ``scanIntervalMultiplier``.
    public struct PnoSettings: BinderParcelable, Hashable, Sendable {

        public var isConnected = false

        /// The weakest signal to report, in dBm.
        public var min5GHzRssi: Int32 = 0
        public var min24GHzRssi: Int32 = 0
        public var min6GHzRssi: Int32 = 0

        /// How many scans to make before slowing down. Android 14 and later.
        public var scanIterations: Int32 = 0

        /// How much to slow down by. Android 14 and later.
        public var scanIntervalMultiplier: Int32 = 0

        public var networks: [Network]

        /// `PnoSettings.PnoNetwork`.
        public struct Network: Hashable, Sendable {

            /// In quotes, as `WifiConfiguration` has it.
            public var ssid: String?

            /// `FLAG_*` bits.
            public var flags: Int8

            /// `AUTH_CODE_*` bits.
            public var authentication: Int8

            /// In MHz.
            public var frequencies: [Int32]

            public init(ssid: String, flags: Int8 = 0, authentication: Int8 = 0, frequencies: [Int32] = []) {
                self.ssid = ssid
                self.flags = flags
                self.authentication = authentication
                self.frequencies = frequencies
            }

            fileprivate init(from reader: inout Parcel.Reader) throws {
                ssid = try reader.readString()
                flags = Int8(truncatingIfNeeded: try reader.readInt32())
                authentication = Int8(truncatingIfNeeded: try reader.readInt32())
                frequencies = try reader.readInt32Array() ?? []
            }

            fileprivate func write(to parcel: inout Parcel) {
                parcel.appendOptionalString(ssid)
                parcel.append(Int32(flags))
                parcel.append(Int32(authentication))
                parcel.appendInt32Array(frequencies)
            }
        }

        public init(networks: [Network]) {
            self.networks = networks
        }

        public init(from reader: inout Parcel.Reader) throws {
            isConnected = try reader.readBool()
            min5GHzRssi = try reader.readInt32()
            min24GHzRssi = try reader.readInt32()
            min6GHzRssi = try reader.readInt32()
            if AndroidRelease.current >= .android14 {
                scanIterations = try reader.readInt32()
                scanIntervalMultiplier = try reader.readInt32()
            }
            networks = try reader.readArray { try Network(from: &$0) } ?? []
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(isConnected)
            parcel.append(min5GHzRssi)
            parcel.append(min24GHzRssi)
            parcel.append(min6GHzRssi)
            if AndroidRelease.current >= .android14 {
                parcel.append(scanIterations)
                parcel.append(scanIntervalMultiplier)
            }
            parcel.append(Int32(networks.count))
            for network in networks { network.write(to: &parcel) }
        }
    }
}
