import Binder

/// `android.os.BluetoothBatteryStats`: how much each app used Bluetooth.
///
/// Matches `BluetoothBatteryStats.writeToParcel`, unchanged from Android 13,
/// which added it, through 16.
public struct BluetoothBatteryStats: BinderParcelable, Hashable, Sendable {

    public var uidStats: [UidStats] = []

    public init(uidStats: [UidStats] = []) {
        self.uidStats = uidStats
    }

    /// `android.os.BluetoothBatteryStats.UidStats`: how much one app used
    /// Bluetooth.
    ///
    /// Matches `UidStats.writeToParcel`, unchanged from Android 13, which added
    /// it, through 16.
    public struct UidStats: BinderParcelable, Hashable, Sendable {

        public var uid: Int32
        public var scanTimeMillis: Int64 = 0

        /// The part of it without a filter.
        public var unoptimizedScanTimeMillis: Int64 = 0

        public var scanResultCount: Int32 = 0
        public var rxTimeMillis: Int64 = 0
        public var txTimeMillis: Int64 = 0

        public init(uid: Int32) {
            self.uid = uid
        }

        public init(from reader: inout Parcel.Reader) throws {
            uid = try reader.readInt32()
            scanTimeMillis = try reader.readInt64()
            unoptimizedScanTimeMillis = try reader.readInt64()
            scanResultCount = try reader.readInt32()
            rxTimeMillis = try reader.readInt64()
            txTimeMillis = try reader.readInt64()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(uid)
            parcel.append(scanTimeMillis)
            parcel.append(unoptimizedScanTimeMillis)
            parcel.append(scanResultCount)
            parcel.append(rxTimeMillis)
            parcel.append(txTimeMillis)
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        uidStats = try reader.readArray { try UidStats(from: &$0) } ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(uidStats.count))
        for value in uidStats { try value.write(to: &parcel) }
    }
}
