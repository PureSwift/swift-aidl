import Binder

/// `android.content.SyncInfo`: a sync that is running.
///
/// Matches `SyncInfo.writeToParcel`, unchanged from Android 11 through 16:
/// the authority id as an `int32`, the account as `writeParcelable` writes an
/// ``Account``, the authority as a string, then the start time as an `int64`.
public struct SyncInfo: BinderParcelable, Hashable, Sendable {

    public var authorityId: Int32
    public var account: Account?
    public var authority: String?

    /// Milliseconds of elapsed realtime since boot.
    public var startTime: Int64

    public init(authorityId: Int32, account: Account?, authority: String?, startTime: Int64) {
        self.authorityId = authorityId
        self.account = account
        self.authority = authority
        self.startTime = startTime
    }

    public init(from reader: inout Parcel.Reader) throws {
        authorityId = try reader.readInt32()
        account = try reader.readParcelable(Account.self)
        authority = try reader.readString()
        startTime = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(authorityId)
        try parcel.appendParcelable(account)
        parcel.appendOptionalString(authority)
        parcel.append(startTime)
    }
}
