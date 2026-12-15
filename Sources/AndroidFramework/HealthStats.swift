import Binder

/// `android.os.health.HealthStats`: battery use measurements of a user,
/// process, package or service.
///
/// Matches what `HealthStatsWriter.flattenToParcel` writes and `HealthStats`
/// reads, unchanged from Android 11 through 16: the data type as a string,
/// then each map as an `int32` count followed by its entries. The outer keys
/// are the `int32` constants of the class ``dataType`` names, in ascending
/// order, as Java looks them up with a binary search. The inner keys are
/// strings.
public struct HealthStats: BinderParcelable, Hashable, Sendable {

    /// Which keys the maps have, such as `"UidHealthStats"`.
    public var dataType: String?

    /// `TYPE_TIMER` values.
    public var timer: [Int32: TimerStat]

    /// `TYPE_MEASUREMENT` values.
    public var measurement: [Int32: Int64]

    /// `TYPE_STATS` values: more stats by name, such as a user's processes.
    public var stats: [Int32: [String: HealthStats]]

    /// `TYPE_TIMERS` values: timers by name, such as a user's wake locks.
    public var timers: [Int32: [String: TimerStat]]

    /// `TYPE_MEASUREMENTS` values: measurements by name.
    public var measurements: [Int32: [String: Int64]]

    public init(
        dataType: String?, timer: [Int32: TimerStat] = [:], measurement: [Int32: Int64] = [:],
        stats: [Int32: [String: HealthStats]] = [:], timers: [Int32: [String: TimerStat]] = [:],
        measurements: [Int32: [String: Int64]] = [:]
    ) {
        self.dataType = dataType
        self.timer = timer
        self.measurement = measurement
        self.stats = stats
        self.timers = timers
        self.measurements = measurements
    }

    public init(from reader: inout Parcel.Reader) throws {
        self = try Nesting.deeper(&reader) { try Self(contentsFrom: &$0) }
    }

    private init(contentsFrom reader: inout Parcel.Reader) throws {
        dataType = try reader.readString()
        timer = try Self.readMap(from: &reader) { try TimerStat(from: &$0) }
        measurement = try Self.readMap(from: &reader) { try $0.readInt64() }
        stats = try Self.readMap(from: &reader) { try Self.readNamed(from: &$0) { try HealthStats(from: &$0) } }
        timers = try Self.readMap(from: &reader) { try Self.readNamed(from: &$0) { try TimerStat(from: &$0) } }
        measurements = try Self.readMap(from: &reader) { try Self.readNamed(from: &$0) { try $0.readInt64() } }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(dataType)
        try Self.write(timer, to: &parcel) { try $0.write(to: &$1) }
        try Self.write(measurement, to: &parcel) { $1.append($0) }
        try Self.write(stats, to: &parcel) { try Self.write($0, to: &$1) { try $0.write(to: &$1) } }
        try Self.write(timers, to: &parcel) { try Self.write($0, to: &$1) { try $0.write(to: &$1) } }
        try Self.write(measurements, to: &parcel) { try Self.write($0, to: &$1) { $1.append($0) } }
    }

    private static func readMap<Value>(
        from reader: inout Parcel.Reader, value: (inout Parcel.Reader) throws -> Value
    ) throws -> [Int32: Value] {
        let entries = try reader.readArray { (try $0.readInt32(), try value(&$0)) } ?? []
        return Dictionary(entries) { $1 }
    }

    private static func readNamed<Value>(
        from reader: inout Parcel.Reader, value: (inout Parcel.Reader) throws -> Value
    ) throws -> [String: Value] {
        let entries = try reader.readArray { (try $0.readString() ?? "", try value(&$0)) } ?? []
        return Dictionary(entries) { $1 }
    }

    private static func write<Value>(
        _ map: [Int32: Value], to parcel: inout Parcel, value: (Value, inout Parcel) throws -> Void
    ) throws {
        parcel.append(Int32(map.count))
        for (key, element) in map.sorted(by: { $0.key < $1.key }) {
            parcel.append(key)
            try value(element, &parcel)
        }
    }

    private static func write<Value>(
        _ map: [String: Value], to parcel: inout Parcel, value: (Value, inout Parcel) throws -> Void
    ) throws {
        parcel.append(Int32(map.count))
        for (key, element) in map.sorted(by: { $0.key < $1.key }) {
            parcel.append(key)
            try value(element, &parcel)
        }
    }
}
