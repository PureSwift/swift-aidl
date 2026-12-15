import Binder

/// `android.util.RecurrenceRule`: when a cycle starts and how often it
/// repeats.
///
/// Matches `RecurrenceRule.writeToParcel`, unchanged from Android 11 through
/// 16: the start and end as Java `ZonedDateTime.toString` strings, then the
/// period as a `Period.toString` string, each `nil` when absent. They are
/// carried as Java formats them, such as `2024-01-01T00:00-08:00[America/Los_Angeles]`
/// and `P1M`.
public struct RecurrenceRule: BinderParcelable, Hashable, Sendable {

    public var start: String?
    public var end: String?
    public var period: String?

    public init(start: String?, end: String? = nil, period: String?) {
        self.start = start
        self.end = end
        self.period = period
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(start: try reader.readString(), end: try reader.readString(), period: try reader.readString())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(start)
        parcel.appendOptionalString(end)
        parcel.appendOptionalString(period)
    }
}

/// `android.telephony.SubscriptionPlan`: a carrier's data plan for a
/// subscription.
///
/// Matches `SubscriptionPlan.writeToParcel` for ``AndroidRelease/current``:
/// the cycle rule as `writeParcelable` writes it, the title and summary as
/// `CharSequence`s, the data limit, limit behavior, data usage and usage time,
/// the network types as an `int32` array, then, from Android 16, the
/// subscription status.
public struct SubscriptionPlan: BinderParcelable, Hashable, Sendable {

    public var cycleRule: RecurrenceRule?
    public var title: CharSequence?
    public var summary: CharSequence?

    /// The data limit, in bytes; `-1` for unknown, `Int64.max` for unlimited.
    public var dataLimitBytes: Int64

    /// `LIMIT_BEHAVIOR_*`.
    public var dataLimitBehavior: Int32

    /// Data used this cycle, in bytes; `-1` for unknown.
    public var dataUsageBytes: Int64

    /// When ``dataUsageBytes`` was measured, in milliseconds since the epoch.
    public var dataUsageTime: Int64

    /// The `TelephonyManager.NETWORK_TYPE_*` values the plan covers.
    public var networkTypes: [Int32]?

    /// `SUBSCRIPTION_STATUS_*`. Not written before Android 16.
    public var subscriptionStatus: Int32

    public init(
        cycleRule: RecurrenceRule?, title: CharSequence? = nil, summary: CharSequence? = nil, dataLimitBytes: Int64 = -1,
        dataLimitBehavior: Int32 = -1, dataUsageBytes: Int64 = -1, dataUsageTime: Int64 = -1,
        networkTypes: [Int32]? = nil, subscriptionStatus: Int32 = 0
    ) {
        self.cycleRule = cycleRule
        self.title = title
        self.summary = summary
        self.dataLimitBytes = dataLimitBytes
        self.dataLimitBehavior = dataLimitBehavior
        self.dataUsageBytes = dataUsageBytes
        self.dataUsageTime = dataUsageTime
        self.networkTypes = networkTypes
        self.subscriptionStatus = subscriptionStatus
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.cycleRule = try reader.readParcelable(RecurrenceRule.self)
        self.title = try reader.readCharSequence()
        self.summary = try reader.readCharSequence()
        self.dataLimitBytes = try reader.readInt64()
        self.dataLimitBehavior = try reader.readInt32()
        self.dataUsageBytes = try reader.readInt64()
        self.dataUsageTime = try reader.readInt64()
        self.networkTypes = try reader.readInt32Array()
        self.subscriptionStatus = AndroidRelease.current >= .android16 ? try reader.readInt32() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(cycleRule)
        try parcel.appendCharSequence(title)
        try parcel.appendCharSequence(summary)
        parcel.append(dataLimitBytes)
        parcel.append(dataLimitBehavior)
        parcel.append(dataUsageBytes)
        parcel.append(dataUsageTime)
        parcel.appendInt32Array(networkTypes)
        if AndroidRelease.current >= .android16 { parcel.append(subscriptionStatus) }
    }
}
