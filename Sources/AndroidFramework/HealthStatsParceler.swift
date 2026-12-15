import Binder

/// `android.os.health.HealthStatsParceler`: carries a ``HealthStats``, which
/// is not a parcelable in Java, and writes nothing else.
public struct HealthStatsParceler: BinderParcelable, Hashable, Sendable {

    public var healthStats: HealthStats

    public init(_ healthStats: HealthStats) {
        self.healthStats = healthStats
    }

    public init(from reader: inout Parcel.Reader) throws {
        healthStats = try HealthStats(from: &reader)
    }

    public func write(to parcel: inout Parcel) throws {
        try healthStats.write(to: &parcel)
    }
}
