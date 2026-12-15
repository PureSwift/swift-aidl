import Binder

/// `android.net.NetworkPolicy`: how much data a network may use, and when to
/// warn.
///
/// Matches `NetworkPolicy.writeToParcel`, unchanged from Android 11 through
/// 16: the template and cycle as `writeParcelable` writes a
/// ``NetworkTemplate`` and ``RecurrenceRule``, the limits and snooze times as
/// `int64`s, then two flags as `int32`s.
public struct NetworkPolicy: BinderParcelable, Hashable, Sendable {

    /// The networks it applies to.
    public var template: NetworkTemplate?

    /// When usage starts again from zero.
    public var cycleRule: RecurrenceRule?

    /// `WARNING_DISABLED` (`-1`) for no warning.
    public var warningBytes: Int64

    /// `LIMIT_DISABLED` (`-1`) for no limit.
    public var limitBytes: Int64

    /// When the user dismissed the warning, in milliseconds since the Unix
    /// epoch, or `SNOOZE_NEVER` (`-1`), like the next two.
    public var lastWarningSnooze: Int64
    public var lastLimitSnooze: Int64
    public var lastRapidSnooze: Int64
    public var isMetered: Bool

    /// Whether the system made the policy rather than the user.
    public var isInferred: Bool

    public init(
        template: NetworkTemplate?, cycleRule: RecurrenceRule?, warningBytes: Int64 = -1,
        limitBytes: Int64 = -1, lastWarningSnooze: Int64 = -1, lastLimitSnooze: Int64 = -1,
        lastRapidSnooze: Int64 = -1, isMetered: Bool = true, isInferred: Bool = false
    ) {
        self.template = template
        self.cycleRule = cycleRule
        self.warningBytes = warningBytes
        self.limitBytes = limitBytes
        self.lastWarningSnooze = lastWarningSnooze
        self.lastLimitSnooze = lastLimitSnooze
        self.lastRapidSnooze = lastRapidSnooze
        self.isMetered = isMetered
        self.isInferred = isInferred
    }

    public init(from reader: inout Parcel.Reader) throws {
        template = try reader.readParcelable(NetworkTemplate.self)
        cycleRule = try reader.readParcelable(RecurrenceRule.self)
        warningBytes = try reader.readInt64()
        limitBytes = try reader.readInt64()
        lastWarningSnooze = try reader.readInt64()
        lastLimitSnooze = try reader.readInt64()
        lastRapidSnooze = try reader.readInt64()
        isMetered = try reader.readInt32() != 0
        isInferred = try reader.readInt32() != 0
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(template)
        try parcel.appendParcelable(cycleRule)
        parcel.append(warningBytes)
        parcel.append(limitBytes)
        parcel.append(lastWarningSnooze)
        parcel.append(lastLimitSnooze)
        parcel.append(lastRapidSnooze)
        parcel.append(Int32(isMetered ? 1 : 0))
        parcel.append(Int32(isInferred ? 1 : 0))
    }
}
