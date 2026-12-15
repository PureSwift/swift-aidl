import Binder

/// `android.content.pm.PackageItemInfo`: the fields every package manifest
/// item shares, written first by ``ApplicationInfo`` and ``ComponentInfo``.
///
/// Matches `PackageItemInfo.writeToParcel` for ``AndroidRelease/current``:
/// `isArchived` is written from Android 15.
public struct PackageItemInfo: BinderParcelable, Equatable, Sendable {

    /// The item's name, such as a fully qualified class name.
    public var name: String?

    /// The package the item belongs to.
    public var packageName: String?

    /// The label's string resource, or `0`.
    public var labelRes: Int32 = 0

    /// A label given in the manifest as text rather than a resource.
    public var nonLocalizedLabel: CharSequence?

    /// The icon's drawable resource, or `0`.
    public var icon: Int32 = 0

    /// The logo's drawable resource, or `0`.
    public var logo: Int32 = 0

    /// The `<meta-data>` values, when requested.
    public var metaData: Bundle?

    /// The TV banner's drawable resource, or `0`.
    public var banner: Int32 = 0

    /// `SHOW_USER_ICON_*`.
    public var showUserIcon: Int32 = -10000

    /// Whether the package is archived.
    public var isArchived = false

    public init(name: String? = nil, packageName: String? = nil) {
        self.name = name
        self.packageName = packageName
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        name = try reader.readString8()
        packageName = try reader.readString8()
        labelRes = try reader.readInt32()
        nonLocalizedLabel = try reader.readCharSequence()
        icon = try reader.readInt32()
        logo = try reader.readInt32()
        metaData = try reader.readBundle()
        banner = try reader.readInt32()
        showUserIcon = try reader.readInt32()
        if release >= .android15 { isArchived = try reader.readBool() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendString8(name)
        parcel.appendString8(packageName)
        parcel.append(labelRes)
        try parcel.appendCharSequence(nonLocalizedLabel)
        parcel.append(icon)
        parcel.append(logo)
        try parcel.appendBundle(metaData)
        parcel.append(banner)
        parcel.append(showUserIcon)
        if release >= .android15 { parcel.append(isArchived) }
    }
}
