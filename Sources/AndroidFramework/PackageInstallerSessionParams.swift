import Binder

extension PackageInstaller {

    /// `PackageInstaller.SessionParams`: what an install session is for.
    ///
    /// Matches `SessionParams.writeToParcel` for ``AndroidRelease/current``:
    ///
    /// | Release | Change |
    /// |---|---|
    /// | 12 | ``installScenario`` and ``requireUserAction`` added |
    /// | 13 | ``packageSource`` added |
    /// | 14 | the granted permissions become a map of states; ``isApplicationEnabledSettingPersistent`` added |
    /// | 15 | ``rollbackLifetimeMillis``, ``rollbackImpactLevel``, ``developmentInstallFlags``, ``unarchiveId`` and ``dexoptCompilerFilter`` added |
    /// | 16 | ``isAutoInstallDependenciesEnabled`` added |
    public struct SessionParams: BinderParcelable, Equatable, Sendable {

        /// `MODE_FULL_INSTALL` (`1`) or `MODE_INHERIT_EXISTING` (`2`).
        public var mode: Int32

        /// `PackageManager.INSTALL_*`. Java starts with
        /// `INSTALL_ALL_WHITELIST_RESTRICTED_PERMISSIONS`.
        public var installFlags: Int32 = 0x0040_0000

        /// `PackageInfo.INSTALL_LOCATION_*`.
        public var installLocation: Int32 = 1

        /// `PackageManager.INSTALL_REASON_*`.
        public var installReason: Int32 = 0

        /// `PackageManager.INSTALL_SCENARIO_*`. Android 12 and later.
        public var installScenario: Int32 = 0

        /// The size of all the APKs, or `-1` when not known.
        public var sizeBytes: Int64 = -1

        public var appPackageName: String?
        public var appIcon: Bitmap?
        public var appLabel: String?

        /// Where the app came from, the app that asked, and what linked to it.
        public var originatingUri: Uri?
        public var originatingUid: Int32 = -1
        public var referrerUri: Uri?

        public var abiOverride: String?
        public var volumeUuid: String?

        /// `PERMISSION_STATE_*` by permission: granted (`1`) or denied (`2`).
        /// Before Android 14 only the granted ones are written, and `nil` is
        /// not the same as none: it grants all. From Android 14 `nil` is
        /// written as none.
        public var permissionStates: [String: Int32]?

        /// The restricted permissions to allow, or `nil` for none.
        public var allowedRestrictedPermissions: [String]?

        /// `AppOpsManager.MODE_*`.
        public var autoRevokePermissionsMode: Int32 = 3

        public var installerPackageName: String?

        /// The session is a group of others.
        public var isMultiPackage = false

        /// Installed when the device next starts.
        public var isStaged = false

        public var forceQueryableOverride = false

        /// The version that must be installed, or `-1` for any.
        public var requiredInstalledVersionCode: Int64 = -1

        public var dataLoaderParams: DataLoaderParams?

        /// `PackageManager.ROLLBACK_DATA_POLICY_*`.
        public var rollbackDataPolicy: Int32 = 0

        /// `0` for the default. Android 15 and later.
        public var rollbackLifetimeMillis: Int64 = 0

        /// `PackageManager.ROLLBACK_USER_IMPACT_*`. Android 15 and later.
        public var rollbackImpactLevel: Int32 = 0

        /// `USER_ACTION_*`. Android 12 and later.
        public var requireUserAction: Int32 = 0

        /// `PACKAGE_SOURCE_*`. Android 13 and later.
        public var packageSource: Int32 = 0

        /// Android 14 and later.
        public var isApplicationEnabledSettingPersistent = false

        /// Android 15 and later.
        public var developmentInstallFlags: Int32 = 0

        /// The unarchival this is for, or `-1`. Android 15 and later.
        public var unarchiveId: Int32 = -1

        /// Android 15 and later.
        public var dexoptCompilerFilter: String?

        /// Android 16 and later.
        public var isAutoInstallDependenciesEnabled = true

        public init(mode: Int32) {
            self.mode = mode
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            self.init(mode: try reader.readInt32())
            installFlags = try reader.readInt32()
            installLocation = try reader.readInt32()
            installReason = try reader.readInt32()
            if release >= .android12 { installScenario = try reader.readInt32() }
            sizeBytes = try reader.readInt64()
            appPackageName = try reader.readString()
            appIcon = try reader.readParcelable(Bitmap.self)
            appLabel = try reader.readString()
            originatingUri = try Self.readUri(from: &reader)
            originatingUid = try reader.readInt32()
            referrerUri = try Self.readUri(from: &reader)
            abiOverride = try reader.readString()
            volumeUuid = try reader.readString()
            if release >= .android14 {
                permissionStates = try Self.readStates(from: &reader)
            } else {
                permissionStates = try reader.readStringArray().map { permissions in
                    Dictionary(permissions.compactMap { $0.map { ($0, Self.granted) } }, uniquingKeysWith: { $1 })
                }
            }
            allowedRestrictedPermissions = try reader.readStringArray()?.compactMap { $0 }
            autoRevokePermissionsMode = try reader.readInt32()
            installerPackageName = try reader.readString()
            isMultiPackage = try reader.readBool()
            isStaged = try reader.readBool()
            forceQueryableOverride = try reader.readBool()
            requiredInstalledVersionCode = try reader.readInt64()
            dataLoaderParams = try reader.readParcelable(DataLoaderParams.self)
            rollbackDataPolicy = try reader.readInt32()
            if release >= .android15 {
                rollbackLifetimeMillis = try reader.readInt64()
                rollbackImpactLevel = try reader.readInt32()
            }
            if release >= .android12 { requireUserAction = try reader.readInt32() }
            if release >= .android13 { packageSource = try reader.readInt32() }
            if release >= .android14 { isApplicationEnabledSettingPersistent = try reader.readBool() }
            if release >= .android15 {
                developmentInstallFlags = try reader.readInt32()
                unarchiveId = try reader.readInt32()
                dexoptCompilerFilter = try reader.readString()
            }
            if release >= .android16 { isAutoInstallDependenciesEnabled = try reader.readBool() }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(mode)
            parcel.append(installFlags)
            parcel.append(installLocation)
            parcel.append(installReason)
            if release >= .android12 { parcel.append(installScenario) }
            parcel.append(sizeBytes)
            parcel.appendOptionalString(appPackageName)
            try parcel.appendParcelable(appIcon)
            parcel.appendOptionalString(appLabel)
            try Self.write(originatingUri, to: &parcel)
            parcel.append(originatingUid)
            try Self.write(referrerUri, to: &parcel)
            parcel.appendOptionalString(abiOverride)
            parcel.appendOptionalString(volumeUuid)
            if release >= .android14 {
                // `writeMap`.
                try Map((permissionStates ?? [:]).mapValues { .int($0) }).write(to: &parcel)
            } else {
                parcel.appendStringArray(permissionStates?.filter { $0.value == Self.granted }.keys.sorted())
            }
            parcel.appendStringArray(allowedRestrictedPermissions)
            parcel.append(autoRevokePermissionsMode)
            parcel.appendOptionalString(installerPackageName)
            parcel.append(isMultiPackage)
            parcel.append(isStaged)
            parcel.append(forceQueryableOverride)
            parcel.append(requiredInstalledVersionCode)
            try parcel.appendParcelable(dataLoaderParams)
            parcel.append(rollbackDataPolicy)
            if release >= .android15 {
                parcel.append(rollbackLifetimeMillis)
                parcel.append(rollbackImpactLevel)
            }
            if release >= .android12 { parcel.append(requireUserAction) }
            if release >= .android13 { parcel.append(packageSource) }
            if release >= .android14 { parcel.append(isApplicationEnabledSettingPersistent) }
            if release >= .android15 {
                parcel.append(developmentInstallFlags)
                parcel.append(unarchiveId)
                parcel.appendOptionalString(dexoptCompilerFilter)
            }
            if release >= .android16 { parcel.append(isAutoInstallDependenciesEnabled) }
        }

        /// `PERMISSION_STATE_GRANTED`.
        private static let granted: Int32 = 1

        /// `readMap` of strings and integers. Any other value throws.
        private static func readStates(from reader: inout Parcel.Reader) throws -> [String: Int32] {
            var states = [String: Int32]()
            for entry in try Map.read(from: &reader)?.entries ?? [] {
                guard case let .string(permission) = entry.key, case let .int(state) = entry.value else {
                    throw ParcelableClassError(expected: "java.lang.Integer", actual: "\(entry.value)")
                }
                states[permission] = state
            }
            return states
        }

        /// `writeParcelable`, which names the subclass of `Uri`.
        private static func write(_ uri: Uri?, to parcel: inout Parcel) throws {
            parcel.appendOptionalString(uri.map { _ in "android.net.Uri$StringUri" })
            try uri?.write(to: &parcel)
        }

        private static func readUri(from reader: inout Parcel.Reader) throws -> Uri? {
            guard let name = try reader.readString() else { return nil }
            guard ["StringUri", "OpaqueUri", "HierarchicalUri"].contains(where: { name == "android.net.Uri$" + $0 }) else {
                throw ParcelableClassError(expected: "android.net.Uri$StringUri", actual: name)
            }
            return try Uri(from: &reader)
        }
    }
}

/// `android.content.pm.DataLoaderParams`: what streams an app's files to it
/// while it installs.
///
/// Written as the structured parcelable `DataLoaderParamsParcel`, unchanged
/// from Android 11 through 16: its size, which counts itself, then the fields.
/// Those a shorter one leaves out take their defaults, and bytes after the
/// ones this knows are skipped.
public struct DataLoaderParams: JavaParcelable, Hashable {

    public static var javaClassName: String { "android.content.pm.DataLoaderParamsParcel" }

    /// `DataLoaderType`: none (`0`), streaming (`1`) or incremental (`2`).
    public var type: Int32

    /// The data loader service. Its class name can be empty.
    public var packageName: String
    public var className: String

    /// For the service to read.
    public var arguments: String

    public init(type: Int32, packageName: String, className: String = "", arguments: String = "") {
        self.type = type
        self.packageName = packageName
        self.className = className
        self.arguments = arguments
    }

    public init(from reader: inout Parcel.Reader) throws {
        let start = reader.offset
        let size = try reader.readInt32()
        guard size >= 4, size.isMultiple(of: 4) else { throw ParcelError.invalidLength(size) }
        let end = start + Int(size)
        self.init(type: 0, packageName: "")
        if reader.offset < end { type = try reader.readInt32() }
        if reader.offset < end { packageName = try reader.readString() ?? "" }
        if reader.offset < end { className = try reader.readString() ?? "" }
        if reader.offset < end { arguments = try reader.readString() ?? "" }
        guard reader.offset <= end else { throw ParcelError.invalidLength(size) }
        _ = try reader.read(count: end - reader.offset)
    }

    public func write(to parcel: inout Parcel) throws {
        var fields = Parcel()
        writeFields(to: &fields)
        parcel.append(Int32(4 + fields.count))
        writeFields(to: &parcel)
    }

    private func writeFields(to parcel: inout Parcel) {
        parcel.append(type)
        parcel.append(packageName)
        parcel.append(className)
        parcel.append(arguments)
    }
}
