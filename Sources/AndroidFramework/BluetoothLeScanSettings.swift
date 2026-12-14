import Binder

/// `android.bluetooth.le.ScanSettings`: how to scan for Bluetooth LE devices.
/// Named for its package, like ``BluetoothLeScanResult``.
///
/// Matches `ScanSettings.writeToParcel`, unchanged from Android 11 through
/// 16: the mode, callback type and result type as `int32`s, the report delay
/// as an `int64`, then the match mode, match count, legacy flag and PHY as
/// `int32`s.
public struct BluetoothLeScanSettings: BinderParcelable, Hashable, Sendable {

    /// `SCAN_MODE_*`, such as `SCAN_MODE_LOW_LATENCY` (`2`).
    public var scanMode: Int32

    /// `CALLBACK_TYPE_*` bits, such as `CALLBACK_TYPE_ALL_MATCHES` (`1`).
    public var callbackType: Int32
    public var scanResultType: Int32

    /// How long to batch results for, or `0` to report each at once.
    public var reportDelayMillis: Int64

    /// `MATCH_MODE_AGGRESSIVE` (`1`) or `MATCH_MODE_STICKY` (`2`).
    public var matchMode: Int32

    /// `MATCH_NUM_*`, such as `MATCH_NUM_MAX_ADVERTISEMENT` (`3`).
    public var numberOfMatchesPerFilter: Int32

    /// Report only the advertising of Bluetooth 4.x.
    public var isLegacy: Bool

    /// `BluetoothDevice.PHY_LE_*`, or `PHY_LE_ALL_SUPPORTED` (`255`).
    public var phy: Int32

    public init(
        scanMode: Int32 = 0, callbackType: Int32 = 1, scanResultType: Int32 = 0, reportDelayMillis: Int64 = 0,
        matchMode: Int32 = 1, numberOfMatchesPerFilter: Int32 = 3, isLegacy: Bool = true, phy: Int32 = 1
    ) {
        self.scanMode = scanMode
        self.callbackType = callbackType
        self.scanResultType = scanResultType
        self.reportDelayMillis = reportDelayMillis
        self.matchMode = matchMode
        self.numberOfMatchesPerFilter = numberOfMatchesPerFilter
        self.isLegacy = isLegacy
        self.phy = phy
    }

    public init(from reader: inout Parcel.Reader) throws {
        scanMode = try reader.readInt32()
        callbackType = try reader.readInt32()
        scanResultType = try reader.readInt32()
        reportDelayMillis = try reader.readInt64()
        matchMode = try reader.readInt32()
        numberOfMatchesPerFilter = try reader.readInt32()
        isLegacy = try reader.readInt32() != 0
        phy = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(scanMode)
        parcel.append(callbackType)
        parcel.append(scanResultType)
        parcel.append(reportDelayMillis)
        parcel.append(matchMode)
        parcel.append(numberOfMatchesPerFilter)
        parcel.append(Int32(isLegacy ? 1 : 0))
        parcel.append(phy)
    }
}
