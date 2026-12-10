import Binder

/// `android.content.pm.PackageInfo`: everything the package manager reports
/// about an installed package, as `getPackageInfo` and
/// `getInstalledPackages` return it.
///
/// Matches `PackageInfo.writeToParcel` for ``AndroidRelease/current``:
/// `attributions` is written from Android 12, `isActiveApex` from Android 14
/// and the archive time and APEX package name from Android 15.
///
/// `PackageInfo` turns on squashing while it is written: the application of
/// each component is written as a back-reference to ``applicationInfo``, and
/// both are resolved here. Which arrays are filled depends on the
/// `PackageManager.GET_*` flags the caller passed.
public struct PackageInfo: BinderParcelable, Equatable, Sendable {

    public var packageName: String?
    public var splitNames: [String?]?

    /// The lower 32 bits of the version code.
    public var versionCode: Int32 = 0

    /// The upper 32 bits of the version code.
    public var versionCodeMajor: Int32 = 0

    public var versionName: String?
    public var baseRevisionCode: Int32 = 0
    public var splitRevisionCodes: [Int32]?
    public var sharedUserId: String?
    public var sharedUserLabel: Int32 = 0
    public var applicationInfo: ApplicationInfo?
    public var firstInstallTime: Int64 = 0
    public var lastUpdateTime: Int64 = 0
    public var gids: [Int32]?
    public var activities: [ActivityInfo]?
    public var receivers: [ActivityInfo]?
    public var services: [ServiceInfo]?
    public var providers: [ProviderInfo]?
    public var instrumentation: [InstrumentationInfo]?
    public var permissions: [PermissionInfo]?
    public var requestedPermissions: [String?]?

    /// `REQUESTED_PERMISSION_*` bits, one entry per requested permission.
    public var requestedPermissionsFlags: [Int32]?

    /// The signing certificates, from the deprecated `GET_SIGNATURES`.
    public var signatures: [Signature]?

    public var configPreferences: [ConfigurationInfo]?
    public var reqFeatures: [FeatureInfo]?
    public var featureGroups: [FeatureGroupInfo]?
    public var attributions: [Attribution]?

    /// `INSTALL_LOCATION_*`.
    public var installLocation: Int32 = 1

    public var isStub = false
    public var coreApp = false
    public var requiredForAllUsers = false
    public var restrictedAccountType: String?
    public var requiredAccountType: String?
    public var overlayTarget: String?
    public var overlayCategory: String?
    public var overlayPriority: Int32 = 0
    public var overlayIsStatic = false
    public var compileSdkVersion: Int32 = 0
    public var compileSdkVersionCodename: String?
    public var signingInfo: SigningInfo?
    public var isApex = false
    public var isActiveApex = false
    public var archiveTimeMillis: Int64 = 0
    public var apexPackageName: String?

    public init(packageName: String? = nil) {
        self.packageName = packageName
    }

    /// The full version code.
    public var longVersionCode: Int64 {
        get { Int64(versionCodeMajor) << 32 | Int64(UInt32(bitPattern: versionCode)) }
        set {
            versionCodeMajor = Int32(truncatingIfNeeded: newValue >> 32)
            versionCode = Int32(truncatingIfNeeded: newValue)
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        self = try Squashing.$reading.withValue(Squashing.reading ?? Squashing.ReadScope()) {
            try Self(fieldsFrom: &reader)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        try Squashing.$writing.withValue(Squashing.writing ?? Squashing.WriteScope()) {
            try writeFields(to: &parcel)
        }
    }

    private init(fieldsFrom reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        packageName = try reader.readString8()
        splitNames = try reader.readString8Array()
        versionCode = try reader.readInt32()
        versionCodeMajor = try reader.readInt32()
        versionName = try reader.readString8()
        baseRevisionCode = try reader.readInt32()
        splitRevisionCodes = try reader.readInt32Array()
        sharedUserId = try reader.readString8()
        sharedUserLabel = try reader.readInt32()
        applicationInfo = try reader.readPresent(ApplicationInfo.self)
        firstInstallTime = try reader.readInt64()
        lastUpdateTime = try reader.readInt64()
        gids = try reader.readInt32Array()
        activities = try reader.readTypedArray(ActivityInfo.self)
        receivers = try reader.readTypedArray(ActivityInfo.self)
        services = try reader.readTypedArray(ServiceInfo.self)
        providers = try reader.readTypedArray(ProviderInfo.self)
        instrumentation = try reader.readTypedArray(InstrumentationInfo.self)
        permissions = try reader.readTypedArray(PermissionInfo.self)
        requestedPermissions = try reader.readString8Array()
        requestedPermissionsFlags = try reader.readInt32Array()
        signatures = try reader.readTypedArray(Signature.self)
        configPreferences = try reader.readTypedArray(ConfigurationInfo.self)
        reqFeatures = try reader.readTypedArray(FeatureInfo.self)
        featureGroups = try reader.readTypedArray(FeatureGroupInfo.self)
        if release >= .android12 { attributions = try reader.readTypedArray(Attribution.self) }
        installLocation = try reader.readInt32()
        isStub = try reader.readBool()
        coreApp = try reader.readBool()
        requiredForAllUsers = try reader.readBool()
        restrictedAccountType = try reader.readString8()
        requiredAccountType = try reader.readString8()
        overlayTarget = try reader.readString8()
        overlayCategory = try reader.readString8()
        overlayPriority = try reader.readInt32()
        overlayIsStatic = try reader.readBool()
        compileSdkVersion = try reader.readInt32()
        compileSdkVersionCodename = try reader.readString8()
        signingInfo = try reader.readPresent(SigningInfo.self)
        isApex = try reader.readBool()
        if release >= .android14 { isActiveApex = try reader.readBool() }
        if release >= .android15 {
            archiveTimeMillis = try reader.readInt64()
            if try reader.readInt32() != 0 { apexPackageName = try reader.readString8() }
        }
    }

    private func writeFields(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendString8(packageName)
        parcel.appendString8Array(splitNames)
        parcel.append(versionCode)
        parcel.append(versionCodeMajor)
        parcel.appendString8(versionName)
        parcel.append(baseRevisionCode)
        parcel.appendInt32Array(splitRevisionCodes)
        parcel.appendString8(sharedUserId)
        parcel.append(sharedUserLabel)
        try parcel.appendPresent(applicationInfo)
        parcel.append(firstInstallTime)
        parcel.append(lastUpdateTime)
        parcel.appendInt32Array(gids)
        try parcel.appendTypedArray(activities)
        try parcel.appendTypedArray(receivers)
        try parcel.appendTypedArray(services)
        try parcel.appendTypedArray(providers)
        try parcel.appendTypedArray(instrumentation)
        try parcel.appendTypedArray(permissions)
        parcel.appendString8Array(requestedPermissions)
        parcel.appendInt32Array(requestedPermissionsFlags)
        try parcel.appendTypedArray(signatures)
        try parcel.appendTypedArray(configPreferences)
        try parcel.appendTypedArray(reqFeatures)
        try parcel.appendTypedArray(featureGroups)
        if release >= .android12 { try parcel.appendTypedArray(attributions) }
        parcel.append(installLocation)
        parcel.append(isStub)
        parcel.append(coreApp)
        parcel.append(requiredForAllUsers)
        parcel.appendString8(restrictedAccountType)
        parcel.appendString8(requiredAccountType)
        parcel.appendString8(overlayTarget)
        parcel.appendString8(overlayCategory)
        parcel.append(overlayPriority)
        parcel.append(overlayIsStatic)
        parcel.append(compileSdkVersion)
        parcel.appendString8(compileSdkVersionCodename)
        try parcel.appendPresent(signingInfo)
        parcel.append(isApex)
        if release >= .android14 { parcel.append(isActiveApex) }
        guard release >= .android15 else { return }
        parcel.append(archiveTimeMillis)
        if let apexPackageName {
            parcel.append(Int32(1))
            parcel.appendString8(apexPackageName)
        } else {
            parcel.append(Int32(0))
        }
    }
}
