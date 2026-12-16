import Binder

/// `android.os.connectivity.GpsBatteryStats`: how much satellite positioning
/// was used, and what it cost.
///
/// Matches `GpsBatteryStats.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct GpsBatteryStats: BinderParcelable, Hashable, Sendable {

    public var loggingDurationMillis: Int64 = 0
    public var energyConsumedMaMillis: Int64 = 0

    /// By signal quality, poor then good. Java reads only an array of two.
    public var timeInSignalQualityLevelMillis: [Int64]? = [0, 0]

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        loggingDurationMillis = try reader.readInt64()
        energyConsumedMaMillis = try reader.readInt64()
        timeInSignalQualityLevelMillis = try reader.readInt64Array()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(loggingDurationMillis)
        parcel.append(energyConsumedMaMillis)
        parcel.appendInt64Array(timeInSignalQualityLevelMillis)
    }
}
