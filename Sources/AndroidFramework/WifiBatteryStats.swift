import Binder

/// `android.os.connectivity.WifiBatteryStats`: how much Wi-Fi was used, and
/// what it cost.
///
/// Matches `WifiBatteryStats.writeToParcel`, unchanged from Android 11
/// through 16.
public struct WifiBatteryStats: BinderParcelable, Hashable, Sendable {

    public var loggingDurationMillis: Int64 = 0
    public var kernelActiveTimeMillis: Int64 = 0
    public var sentPackets: Int64 = 0
    public var sentBytes: Int64 = 0
    public var receivedPackets: Int64 = 0
    public var receivedBytes: Int64 = 0
    public var sleepTimeMillis: Int64 = 0
    public var scanTimeMillis: Int64 = 0
    public var idleTimeMillis: Int64 = 0
    public var rxTimeMillis: Int64 = 0
    public var txTimeMillis: Int64 = 0
    public var energyConsumedMaMillis: Int64 = 0
    public var appScanRequestCount: Int64 = 0

    /// By `BatteryStats.WIFI_STATE_*`.
    public var timeInStateMillis: [Int64]?

    /// By signal strength.
    public var timeInRxSignalStrengthLevelMillis: [Int64]?

    /// By `BatteryStats.WIFI_SUPPL_STATE_*`.
    public var timeInSupplicantStateMillis: [Int64]?

    public var monitoredRailChargeConsumedMaMillis: Int64 = 0

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        loggingDurationMillis = try reader.readInt64()
        kernelActiveTimeMillis = try reader.readInt64()
        sentPackets = try reader.readInt64()
        sentBytes = try reader.readInt64()
        receivedPackets = try reader.readInt64()
        receivedBytes = try reader.readInt64()
        sleepTimeMillis = try reader.readInt64()
        scanTimeMillis = try reader.readInt64()
        idleTimeMillis = try reader.readInt64()
        rxTimeMillis = try reader.readInt64()
        txTimeMillis = try reader.readInt64()
        energyConsumedMaMillis = try reader.readInt64()
        appScanRequestCount = try reader.readInt64()
        timeInStateMillis = try reader.readInt64Array()
        timeInRxSignalStrengthLevelMillis = try reader.readInt64Array()
        timeInSupplicantStateMillis = try reader.readInt64Array()
        monitoredRailChargeConsumedMaMillis = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(loggingDurationMillis)
        parcel.append(kernelActiveTimeMillis)
        parcel.append(sentPackets)
        parcel.append(sentBytes)
        parcel.append(receivedPackets)
        parcel.append(receivedBytes)
        parcel.append(sleepTimeMillis)
        parcel.append(scanTimeMillis)
        parcel.append(idleTimeMillis)
        parcel.append(rxTimeMillis)
        parcel.append(txTimeMillis)
        parcel.append(energyConsumedMaMillis)
        parcel.append(appScanRequestCount)
        parcel.appendInt64Array(timeInStateMillis)
        parcel.appendInt64Array(timeInRxSignalStrengthLevelMillis)
        parcel.appendInt64Array(timeInSupplicantStateMillis)
        parcel.append(monitoredRailChargeConsumedMaMillis)
    }
}
