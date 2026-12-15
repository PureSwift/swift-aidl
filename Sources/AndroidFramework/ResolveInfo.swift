import Binder

/// `android.content.pm.ResolveInfo`: a component that matched an intent, as
/// `PackageManager.queryIntentActivities` and its relatives return them.
///
/// Matches `ResolveInfo.writeToParcel` for ``AndroidRelease/current``:
/// `isAutoResolutionAllowed` is written from Android 12 and `userHandle` from
/// Android 14. The component, its application and its filter follow the same
/// setting.
public struct ResolveInfo: BinderParcelable, Equatable, Sendable {

    /// The component that matched.
    public enum Component: Equatable, Sendable {
        case activity(ActivityInfo)
        case service(ServiceInfo)
        case provider(ProviderInfo)
    }

    public var component: Component?

    /// The filter that matched, when requested.
    public var filter: IntentFilter?

    public var priority: Int32 = 0
    public var preferredOrder: Int32 = 0

    /// `IntentFilter.MATCH_CATEGORY_*` and `MATCH_ADJUSTMENT_*` bits.
    public var match: Int32 = 0

    public var specificIndex: Int32 = -1
    public var labelRes: Int32 = 0
    public var nonLocalizedLabel: CharSequence?
    public var icon: Int32 = 0

    /// The package to load resources from, when not the component's.
    public var resolvePackageName: String?

    public var targetUserId: Int32 = -2
    public var system = false
    public var noResourceId = false
    public var iconResourceId: Int32 = 0
    public var handleAllWebDataURI = false
    public var isAutoResolutionAllowed = true
    public var isInstantAppAvailable = false

    /// The user the component belongs to; `-2`, the default, is the current
    /// user.
    public var userHandle: Int32 = -2

    public init(_ component: Component? = nil) {
        self.component = component
    }

    /// The activity, when the component is one.
    public var activityInfo: ActivityInfo? {
        if case let .activity(info)? = component { return info }
        return nil
    }

    /// The service, when the component is one.
    public var serviceInfo: ServiceInfo? {
        if case let .service(info)? = component { return info }
        return nil
    }

    /// The provider, when the component is one.
    public var providerInfo: ProviderInfo? {
        if case let .provider(info)? = component { return info }
        return nil
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        switch try reader.readInt32() {
        case 0: component = nil
        case 1: component = .activity(try ActivityInfo(from: &reader))
        case 2: component = .service(try ServiceInfo(from: &reader))
        case 3: component = .provider(try ProviderInfo(from: &reader))
        case let other: throw ParcelError.invalidLength(other)
        }
        filter = try reader.readPresent(IntentFilter.self)
        priority = try reader.readInt32()
        preferredOrder = try reader.readInt32()
        match = try reader.readInt32()
        specificIndex = try reader.readInt32()
        labelRes = try reader.readInt32()
        nonLocalizedLabel = try reader.readCharSequence()
        icon = try reader.readInt32()
        resolvePackageName = try reader.readString8()
        targetUserId = try reader.readInt32()
        system = try reader.readBool()
        noResourceId = try reader.readBool()
        iconResourceId = try reader.readInt32()
        handleAllWebDataURI = try reader.readBool()
        if release >= .android12 { isAutoResolutionAllowed = try reader.readBool() }
        isInstantAppAvailable = try reader.readBool()
        if release >= .android14 { userHandle = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        switch component {
        case nil:
            parcel.append(Int32(0))
        case let .activity(info):
            parcel.append(Int32(1))
            try info.write(to: &parcel)
        case let .service(info):
            parcel.append(Int32(2))
            try info.write(to: &parcel)
        case let .provider(info):
            parcel.append(Int32(3))
            try info.write(to: &parcel)
        }
        try parcel.appendPresent(filter)
        parcel.append(priority)
        parcel.append(preferredOrder)
        parcel.append(match)
        parcel.append(specificIndex)
        parcel.append(labelRes)
        try parcel.appendCharSequence(nonLocalizedLabel)
        parcel.append(icon)
        parcel.appendString8(resolvePackageName)
        parcel.append(targetUserId)
        parcel.append(system)
        parcel.append(noResourceId)
        parcel.append(iconResourceId)
        parcel.append(handleAllWebDataURI)
        if release >= .android12 { parcel.append(isAutoResolutionAllowed) }
        parcel.append(isInstantAppAvailable)
        if release >= .android14 { parcel.append(userHandle) }
    }
}
