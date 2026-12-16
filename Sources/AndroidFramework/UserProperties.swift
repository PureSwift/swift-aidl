import Binder

/// `android.content.pm.UserProperties`: how the system treats a user, such as
/// where it shows a profile's apps.
///
/// Matches `UserProperties.writeToParcel` for ``AndroidRelease/current``, from
/// Android 14, which added it. Android 15 adds the fields marked so, among the
/// others.
///
/// The system leaves out what the caller may not know, and
/// ``presentProperties`` says what it did give: Java throws on asking for one
/// that is not there.
public struct UserProperties: BinderParcelable, Hashable, Sendable {

    /// A bit for each property that has a value.
    public var presentProperties: Property

    /// `SHOW_IN_LAUNCHER_*`.
    public var showInLauncher: Int32 = 0

    public var startsWithParent = false

    /// `SHOW_IN_SETTINGS_*`.
    public var showInSettings: Int32 = 0

    /// `SHOW_IN_QUIET_MODE_*`. Android 15 and later.
    public var showInQuietMode: Int32 = 0

    /// `SHOW_IN_SHARING_SURFACES_*`. Android 15 and later.
    public var showInSharingSurfaces: Int32 = 0

    /// `INHERIT_DEVICE_POLICY_*`.
    public var inheritDevicePolicy: Int32 = 0

    public var usesParentsContacts = false
    public var updatesCrossProfileIntentFiltersOnOTA = false

    /// `CROSS_PROFILE_INTENT_FILTER_ACCESS_LEVEL_*`.
    public var crossProfileIntentFilterAccessControl: Int32 = 0

    /// `CROSS_PROFILE_INTENT_RESOLUTION_STRATEGY_*`.
    public var crossProfileIntentResolutionStrategy: Int32 = 0

    public var isMediaSharedWithParent = false
    public var isCredentialShareableWithParent = false

    /// Android 15 and later.
    public var isAuthAlwaysRequiredToDisableQuietMode = false

    /// Android 15 and later.
    public var allowsStoppingUserWithDelayedLocking = false

    public var deletesAppWithParent = false

    /// Android 15 and later.
    public var isAlwaysVisible = false

    /// `CROSS_PROFILE_CONTENT_SHARING_*`. Android 15 and later.
    public var crossProfileContentSharingStrategy: Int32 = 0

    /// `PROFILE_API_VISIBILITY_*`. Android 15 and later.
    public var profileApiVisibility: Int32 = 0

    /// Android 15 and later.
    public var areItemsRestrictedOnHomeScreen = false

    /// `UserProperties.INDEX_*`, as bits.
    public struct Property: OptionSet, Hashable, Sendable {

        public var rawValue: Int64

        public init(rawValue: Int64) {
            self.rawValue = rawValue
        }

        public static let showInLauncher = Property(rawValue: 1 << 0)
        public static let startWithParent = Property(rawValue: 1 << 1)
        public static let showInSettings = Property(rawValue: 1 << 2)
        public static let inheritDevicePolicy = Property(rawValue: 1 << 3)
        public static let useParentsContacts = Property(rawValue: 1 << 4)
        public static let updateCrossProfileIntentFiltersOnOTA = Property(rawValue: 1 << 5)
        public static let crossProfileIntentFilterAccessControl = Property(rawValue: 1 << 6)
        public static let crossProfileIntentResolutionStrategy = Property(rawValue: 1 << 7)
        public static let mediaSharedWithParent = Property(rawValue: 1 << 8)
        public static let credentialShareableWithParent = Property(rawValue: 1 << 9)
        public static let deleteAppWithParent = Property(rawValue: 1 << 10)
        public static let alwaysVisible = Property(rawValue: 1 << 11)
        public static let showInQuietMode = Property(rawValue: 1 << 12)
        public static let authAlwaysRequiredToDisableQuietMode = Property(rawValue: 1 << 13)
        public static let showInSharingSurfaces = Property(rawValue: 1 << 14)
        public static let crossProfileContentSharingStrategy = Property(rawValue: 1 << 15)
        public static let allowStoppingUserWithDelayedLocking = Property(rawValue: 1 << 16)
        public static let profileApiVisibility = Property(rawValue: 1 << 17)
        public static let itemsRestrictedOnHomeScreen = Property(rawValue: 1 << 18)
    }

    public init(presentProperties: Property = []) {
        self.presentProperties = presentProperties
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        presentProperties = Property(rawValue: try reader.readInt64())
        showInLauncher = try reader.readInt32()
        startsWithParent = try reader.readBool()
        showInSettings = try reader.readInt32()
        if release >= .android15 {
            showInQuietMode = try reader.readInt32()
            showInSharingSurfaces = try reader.readInt32()
        }
        inheritDevicePolicy = try reader.readInt32()
        usesParentsContacts = try reader.readBool()
        updatesCrossProfileIntentFiltersOnOTA = try reader.readBool()
        crossProfileIntentFilterAccessControl = try reader.readInt32()
        crossProfileIntentResolutionStrategy = try reader.readInt32()
        isMediaSharedWithParent = try reader.readBool()
        isCredentialShareableWithParent = try reader.readBool()
        if release >= .android15 {
            isAuthAlwaysRequiredToDisableQuietMode = try reader.readBool()
            allowsStoppingUserWithDelayedLocking = try reader.readBool()
        }
        deletesAppWithParent = try reader.readBool()
        if release >= .android15 {
            isAlwaysVisible = try reader.readBool()
            crossProfileContentSharingStrategy = try reader.readInt32()
            profileApiVisibility = try reader.readInt32()
            areItemsRestrictedOnHomeScreen = try reader.readBool()
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(presentProperties.rawValue)
        parcel.append(showInLauncher)
        parcel.append(startsWithParent)
        parcel.append(showInSettings)
        if release >= .android15 {
            parcel.append(showInQuietMode)
            parcel.append(showInSharingSurfaces)
        }
        parcel.append(inheritDevicePolicy)
        parcel.append(usesParentsContacts)
        parcel.append(updatesCrossProfileIntentFiltersOnOTA)
        parcel.append(crossProfileIntentFilterAccessControl)
        parcel.append(crossProfileIntentResolutionStrategy)
        parcel.append(isMediaSharedWithParent)
        parcel.append(isCredentialShareableWithParent)
        if release >= .android15 {
            parcel.append(isAuthAlwaysRequiredToDisableQuietMode)
            parcel.append(allowsStoppingUserWithDelayedLocking)
        }
        parcel.append(deletesAppWithParent)
        if release >= .android15 {
            parcel.append(isAlwaysVisible)
            parcel.append(crossProfileContentSharingStrategy)
            parcel.append(profileApiVisibility)
            parcel.append(areItemsRestrictedOnHomeScreen)
        }
    }
}
