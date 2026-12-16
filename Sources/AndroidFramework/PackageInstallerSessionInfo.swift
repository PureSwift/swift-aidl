import Binder

extension PackageInstaller {

    /// `PackageInstaller.SessionInfo`: an install session, and how far it has
    /// come.
    ///
    /// Matches `SessionInfo.writeToParcel` for ``AndroidRelease/current``:
    ///
    /// | Release | Adds |
    /// |---|---|
    /// | 12 | ``installerAttributionTag``, ``installScenario`` and ``requireUserAction`` |
    /// | 13 | ``installerUid`` and ``packageSource`` |
    /// | 14 | ``isPreapprovalRequested``, ``isApplicationEnabledSettingPersistent`` and ``pendingUserActionReason`` |
    /// | 15 | ``rollbackLifetimeMillis`` and ``rollbackImpactLevel`` |
    /// | 16 | ``isAutoInstallingDependenciesEnabled`` |
    public struct SessionInfo: BinderParcelable, Equatable, Sendable {

        public var sessionId: Int32
        public var userId: Int32 = 0
        public var installerPackageName: String?

        /// Android 12 and later.
        public var installerAttributionTag: String?

        public var resolvedBaseCodePath: String?

        /// From `0` to `1`.
        public var progress: Float = 0

        /// No more can be written to it.
        public var isSealed = false

        /// It is open.
        public var isActive = false

        /// `SessionParams.MODE_*`.
        public var mode: Int32 = 0

        /// `PackageManager.INSTALL_REASON_*`.
        public var installReason: Int32 = 0

        /// `PackageManager.INSTALL_SCENARIO_*`. Android 12 and later.
        public var installScenario: Int32 = 0

        public var sizeBytes: Int64 = 0
        public var appPackageName: String?
        public var appIcon: Bitmap?
        public var appLabel: String?

        /// `PackageInfo.INSTALL_LOCATION_*`.
        public var installLocation: Int32 = 0

        public var originatingUri: Uri?
        public var originatingUid: Int32 = 0
        public var referrerUri: Uri?
        public var grantedRuntimePermissions: [String]?
        public var allowedRestrictedPermissions: [String]?

        /// `AppOpsManager.MODE_*`.
        public var autoRevokePermissionsMode: Int32 = 3

        /// `PackageManager.INSTALL_*`.
        public var installFlags: Int32 = 0

        /// The session is a group of others.
        public var isMultiPackage = false

        /// Installed when the device next starts.
        public var isStaged = false

        public var forceQueryable = false

        /// The group it is in, or `-1`.
        public var parentSessionId: Int32 = -1

        public var childSessionIds: [Int32] = []

        /// How far a staged session has come. From Android 13, any session.
        public var isSessionApplied = false
        public var isSessionReady = false
        public var isSessionFailed = false
        public var sessionErrorCode: Int32 = 0
        public var sessionErrorMessage: String?

        public var isCommitted = false

        /// Android 14 and later.
        public var isPreapprovalRequested = false

        /// `PackageManager.ROLLBACK_DATA_POLICY_*`.
        public var rollbackDataPolicy: Int32 = 0

        /// Android 15 and later.
        public var rollbackLifetimeMillis: Int64 = 0

        /// `PackageManager.ROLLBACK_USER_IMPACT_*`. Android 15 and later.
        public var rollbackImpactLevel: Int32 = 0

        public var createdMillis: Int64 = 0

        /// `SessionParams.USER_ACTION_*`. Android 12 and later.
        public var requireUserAction: Int32 = 0

        /// Android 13 and later.
        public var installerUid: Int32 = 0

        /// `PACKAGE_SOURCE_*`. Android 13 and later.
        public var packageSource: Int32 = 0

        /// Android 14 and later.
        public var isApplicationEnabledSettingPersistent = false

        /// `REASON_*`: why the user has to confirm. Android 14 and later.
        public var pendingUserActionReason: Int32 = 0

        /// Android 16 and later.
        public var isAutoInstallingDependenciesEnabled = false

        public init(sessionId: Int32) {
            self.sessionId = sessionId
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            self.init(sessionId: try reader.readInt32())
            userId = try reader.readInt32()
            installerPackageName = try reader.readString()
            if release >= .android12 { installerAttributionTag = try reader.readString() }
            resolvedBaseCodePath = try reader.readString()
            progress = try reader.readFloat()
            isSealed = try reader.readBool()
            isActive = try reader.readBool()
            mode = try reader.readInt32()
            installReason = try reader.readInt32()
            if release >= .android12 { installScenario = try reader.readInt32() }
            sizeBytes = try reader.readInt64()
            appPackageName = try reader.readString()
            appIcon = try reader.readParcelable(Bitmap.self)
            appLabel = try reader.readString()
            installLocation = try reader.readInt32()
            originatingUri = try reader.readParcelableUri()
            originatingUid = try reader.readInt32()
            referrerUri = try reader.readParcelableUri()
            grantedRuntimePermissions = try reader.readStringArray()?.compactMap { $0 }
            allowedRestrictedPermissions = try reader.readStringArray()?.compactMap { $0 }
            autoRevokePermissionsMode = try reader.readInt32()
            installFlags = try reader.readInt32()
            isMultiPackage = try reader.readBool()
            isStaged = try reader.readBool()
            forceQueryable = try reader.readBool()
            parentSessionId = try reader.readInt32()
            childSessionIds = try reader.readInt32Array() ?? []
            isSessionApplied = try reader.readBool()
            isSessionReady = try reader.readBool()
            isSessionFailed = try reader.readBool()
            sessionErrorCode = try reader.readInt32()
            sessionErrorMessage = try reader.readString()
            isCommitted = try reader.readBool()
            if release >= .android14 { isPreapprovalRequested = try reader.readBool() }
            rollbackDataPolicy = try reader.readInt32()
            if release >= .android15 {
                rollbackLifetimeMillis = try reader.readInt64()
                rollbackImpactLevel = try reader.readInt32()
            }
            createdMillis = try reader.readInt64()
            if release >= .android12 { requireUserAction = try reader.readInt32() }
            if release >= .android13 {
                installerUid = try reader.readInt32()
                packageSource = try reader.readInt32()
            }
            if release >= .android14 {
                isApplicationEnabledSettingPersistent = try reader.readBool()
                pendingUserActionReason = try reader.readInt32()
            }
            if release >= .android16 { isAutoInstallingDependenciesEnabled = try reader.readBool() }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(sessionId)
            parcel.append(userId)
            parcel.appendOptionalString(installerPackageName)
            if release >= .android12 { parcel.appendOptionalString(installerAttributionTag) }
            parcel.appendOptionalString(resolvedBaseCodePath)
            parcel.appendFloat(progress)
            parcel.append(isSealed)
            parcel.append(isActive)
            parcel.append(mode)
            parcel.append(installReason)
            if release >= .android12 { parcel.append(installScenario) }
            parcel.append(sizeBytes)
            parcel.appendOptionalString(appPackageName)
            try parcel.appendParcelable(appIcon)
            parcel.appendOptionalString(appLabel)
            parcel.append(installLocation)
            try parcel.appendParcelableUri(originatingUri)
            parcel.append(originatingUid)
            try parcel.appendParcelableUri(referrerUri)
            parcel.appendStringArray(grantedRuntimePermissions)
            parcel.appendStringArray(allowedRestrictedPermissions)
            parcel.append(autoRevokePermissionsMode)
            parcel.append(installFlags)
            parcel.append(isMultiPackage)
            parcel.append(isStaged)
            parcel.append(forceQueryable)
            parcel.append(parentSessionId)
            parcel.appendInt32Array(childSessionIds)
            parcel.append(isSessionApplied)
            parcel.append(isSessionReady)
            parcel.append(isSessionFailed)
            parcel.append(sessionErrorCode)
            parcel.appendOptionalString(sessionErrorMessage)
            parcel.append(isCommitted)
            if release >= .android14 { parcel.append(isPreapprovalRequested) }
            parcel.append(rollbackDataPolicy)
            if release >= .android15 {
                parcel.append(rollbackLifetimeMillis)
                parcel.append(rollbackImpactLevel)
            }
            parcel.append(createdMillis)
            if release >= .android12 { parcel.append(requireUserAction) }
            if release >= .android13 {
                parcel.append(installerUid)
                parcel.append(packageSource)
            }
            if release >= .android14 {
                parcel.append(isApplicationEnabledSettingPersistent)
                parcel.append(pendingUserActionReason)
            }
            if release >= .android16 { parcel.append(isAutoInstallingDependenciesEnabled) }
        }
    }
}
