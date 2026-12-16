import Binder

/// `android.content.pm.PermissionGroupInfo`: a group of permissions, as the
/// user is asked for them.
///
/// Matches `PermissionGroupInfo.writeToParcel` from Android 11 through 16: the
/// ``PackageItemInfo``, whose fields depend on the release, then its own.
public struct PermissionGroupInfo: BinderParcelable, Equatable, Sendable {

    /// The fields shared with other manifest items.
    public var item: PackageItemInfo

    /// String resources, or `0`.
    public var descriptionRes: Int32 = 0
    public var requestRes: Int32 = 0
    public var requestDetailRes: Int32 = 0
    public var backgroundRequestRes: Int32 = 0
    public var backgroundRequestDetailRes: Int32 = 0

    /// A description given as text rather than a resource.
    public var nonLocalizedDescription: CharSequence?

    /// `FLAG_PERSONAL_INFO` (`1`).
    public var flags: Int32 = 0

    /// Higher ones are listed first.
    public var priority: Int32 = 0

    public init(item: PackageItemInfo) {
        self.item = item
    }

    public init(from reader: inout Parcel.Reader) throws {
        item = try PackageItemInfo(from: &reader)
        descriptionRes = try reader.readInt32()
        requestRes = try reader.readInt32()
        requestDetailRes = try reader.readInt32()
        backgroundRequestRes = try reader.readInt32()
        backgroundRequestDetailRes = try reader.readInt32()
        nonLocalizedDescription = try reader.readCharSequence()
        flags = try reader.readInt32()
        priority = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try item.write(to: &parcel)
        parcel.append(descriptionRes)
        parcel.append(requestRes)
        parcel.append(requestDetailRes)
        parcel.append(backgroundRequestRes)
        parcel.append(backgroundRequestDetailRes)
        try parcel.appendCharSequence(nonLocalizedDescription)
        parcel.append(flags)
        parcel.append(priority)
    }
}
