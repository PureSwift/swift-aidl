import Binder

/// `android.content.SyncAdapterType`: a sync adapter, by the authority and
/// account type it syncs.
///
/// Matches `SyncAdapterType.writeToParcel`, unchanged from Android 11 through
/// 16: the authority and account type as strings, four flags as `int32`s,
/// then the settings activity and package as strings. Java does not write a
/// key, which has only the first two.
public struct SyncAdapterType: BinderParcelable, Hashable, Sendable {

    public var authority: String?
    public var accountType: String?
    public var userVisible: Bool
    public var supportsUploading: Bool
    public var isAlwaysSyncable: Bool
    public var allowParallelSyncs: Bool
    public var settingsActivity: String?
    public var packageName: String?

    public init(
        authority: String?, accountType: String?, userVisible: Bool = true, supportsUploading: Bool = true,
        isAlwaysSyncable: Bool = false, allowParallelSyncs: Bool = false, settingsActivity: String? = nil,
        packageName: String? = nil
    ) {
        self.authority = authority
        self.accountType = accountType
        self.userVisible = userVisible
        self.supportsUploading = supportsUploading
        self.isAlwaysSyncable = isAlwaysSyncable
        self.allowParallelSyncs = allowParallelSyncs
        self.settingsActivity = settingsActivity
        self.packageName = packageName
    }

    public init(from reader: inout Parcel.Reader) throws {
        authority = try reader.readString()
        accountType = try reader.readString()
        userVisible = try reader.readInt32() != 0
        supportsUploading = try reader.readInt32() != 0
        isAlwaysSyncable = try reader.readInt32() != 0
        allowParallelSyncs = try reader.readInt32() != 0
        settingsActivity = try reader.readString()
        packageName = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(authority)
        parcel.appendOptionalString(accountType)
        parcel.append(Int32(userVisible ? 1 : 0))
        parcel.append(Int32(supportsUploading ? 1 : 0))
        parcel.append(Int32(isAlwaysSyncable ? 1 : 0))
        parcel.append(Int32(allowParallelSyncs ? 1 : 0))
        parcel.appendOptionalString(settingsActivity)
        parcel.appendOptionalString(packageName)
    }
}
