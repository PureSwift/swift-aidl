import Binder

/// `android.content.pm.PermissionInfo`: a permission a package declares.
///
/// Matches `PermissionInfo.writeToParcel` as of Android 16.
public struct PermissionInfo: BinderParcelable, Equatable, Sendable {

    /// The fields shared with other manifest items.
    public var item: PackageItemInfo

    /// `PROTECTION_*` and `PROTECTION_FLAG_*` bits.
    public var protectionLevel: Int32 = 0

    /// `FLAG_*` bits.
    public var flags: Int32 = 0

    public var group: String?
    public var backgroundPermission: String?
    public var descriptionRes: Int32 = 0
    public var requestRes: Int32 = 0
    public var nonLocalizedDescription: String?

    /// Certificate digests granted the permission when its protection level
    /// includes `knownSigner`.
    public var knownCerts: [String?]?

    public init(_ item: PackageItemInfo = PackageItemInfo()) {
        self.item = item
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(try PackageItemInfo(from: &reader))
        protectionLevel = try reader.readInt32()
        flags = try reader.readInt32()
        group = try reader.readString8()
        backgroundPermission = try reader.readString8()
        descriptionRes = try reader.readInt32()
        requestRes = try reader.readInt32()
        nonLocalizedDescription = try reader.readCharSequence()
        knownCerts = try reader.readStringArray()
    }

    public func write(to parcel: inout Parcel) throws {
        try item.write(to: &parcel)
        parcel.append(protectionLevel)
        parcel.append(flags)
        parcel.appendString8(group)
        parcel.appendString8(backgroundPermission)
        parcel.append(descriptionRes)
        parcel.append(requestRes)
        parcel.appendCharSequence(nonLocalizedDescription)
        parcel.appendStringArray(knownCerts)
    }
}
