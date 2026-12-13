import Binder

/// `android.content.SyncRequest`: a request to sync an account's data for
/// an authority, once or periodically.
///
/// Matches `SyncRequest.writeToParcel` for ``AndroidRelease/current``: the
/// extras as a ``Bundle``, the flex and run times in seconds as `int64`s,
/// whether it is periodic, disallows metered networks, targets an authority
/// and is expedited, from Android 12 whether it is scheduled as an
/// expedited job, each an `int32` set when it is not `0`, the account as
/// `writeParcelable` writes an ``Account``, then the authority as a string.
public struct SyncRequest: BinderParcelable, Equatable, Sendable {

    public var extras: Bundle?

    /// How early the sync may run, in seconds.
    public var syncFlexTimeSeconds: Int64

    /// When the sync runs, or how often for a periodic one, in seconds.
    public var syncRunTimeSeconds: Int64
    public var isPeriodic: Bool
    public var disallowMetered: Bool
    public var isAuthority: Bool
    public var isExpedited: Bool

    /// Not written before Android 12.
    public var isScheduledAsExpeditedJob: Bool
    public var account: Account?
    public var authority: String?

    public init(
        account: Account?, authority: String?, extras: Bundle? = nil, syncFlexTimeSeconds: Int64 = 0,
        syncRunTimeSeconds: Int64 = 0, isPeriodic: Bool = false, disallowMetered: Bool = false,
        isAuthority: Bool = true, isExpedited: Bool = false, isScheduledAsExpeditedJob: Bool = false
    ) {
        self.account = account
        self.authority = authority
        self.extras = extras
        self.syncFlexTimeSeconds = syncFlexTimeSeconds
        self.syncRunTimeSeconds = syncRunTimeSeconds
        self.isPeriodic = isPeriodic
        self.disallowMetered = disallowMetered
        self.isAuthority = isAuthority
        self.isExpedited = isExpedited
        self.isScheduledAsExpeditedJob = isScheduledAsExpeditedJob
    }

    public init(from reader: inout Parcel.Reader) throws {
        extras = try reader.readBundle()
        syncFlexTimeSeconds = try reader.readInt64()
        syncRunTimeSeconds = try reader.readInt64()
        isPeriodic = try reader.readInt32() != 0
        disallowMetered = try reader.readInt32() != 0
        isAuthority = try reader.readInt32() != 0
        isExpedited = try reader.readInt32() != 0
        isScheduledAsExpeditedJob = AndroidRelease.current >= .android12 ? try reader.readInt32() != 0 : false
        account = try reader.readParcelable(Account.self)
        authority = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendBundle(extras)
        parcel.append(syncFlexTimeSeconds)
        parcel.append(syncRunTimeSeconds)
        var flags = [isPeriodic, disallowMetered, isAuthority, isExpedited]
        if AndroidRelease.current >= .android12 { flags.append(isScheduledAsExpeditedJob) }
        for flag in flags { parcel.append(Int32(flag ? 1 : 0)) }
        try parcel.appendParcelable(account)
        parcel.appendOptionalString(authority)
    }
}
