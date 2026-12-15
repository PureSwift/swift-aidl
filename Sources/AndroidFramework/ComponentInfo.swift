import Binder

/// `android.content.pm.ComponentInfo`: the fields every application
/// component (activity, service, provider or receiver) shares, written first
/// by ``ActivityInfo``, ``ServiceInfo`` and ``ProviderInfo``.
///
/// Matches `ComponentInfo.writeToParcel` for ``AndroidRelease/current``:
/// `attributionTags` is written from Android 12.
public struct ComponentInfo: BinderParcelable, Equatable, Sendable {

    /// The fields shared with other manifest items.
    public var item: PackageItemInfo

    /// The application the component belongs to.
    public var applicationInfo: ApplicationInfo {
        get { applications[0] }
        set { applications = [newValue] }
    }

    /// Always one, in an array since it is large.
    private var applications: [ApplicationInfo]

    public var processName: String?
    public var splitName: String?
    public var attributionTags: [String?]?
    public var descriptionRes: Int32 = 0
    public var enabled = true
    public var exported = false
    public var directBootAware = false

    public init(_ item: PackageItemInfo = PackageItemInfo(), applicationInfo: ApplicationInfo = ApplicationInfo()) {
        self.item = item
        self.applications = [applicationInfo]
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        let item = try PackageItemInfo(from: &reader)
        self.init(item, applicationInfo: try ApplicationInfo(from: &reader))
        processName = try reader.readString8()
        splitName = try reader.readString8()
        if release >= .android12 { attributionTags = try reader.readString8Array() }
        descriptionRes = try reader.readInt32()
        enabled = try reader.readBool()
        exported = try reader.readBool()
        directBootAware = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try item.write(to: &parcel)
        try applicationInfo.write(to: &parcel)
        parcel.appendString8(processName)
        parcel.appendString8(splitName)
        if release >= .android12 { parcel.appendString8Array(attributionTags) }
        parcel.append(descriptionRes)
        parcel.append(enabled)
        parcel.append(exported)
        parcel.append(directBootAware)
    }
}
