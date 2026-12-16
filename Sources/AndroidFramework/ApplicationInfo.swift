import Binder

/// `android.content.pm.ApplicationInfo`: what the system knows about an
/// installed application.
///
/// Matches `ApplicationInfo.writeToParcel` for ``AndroidRelease/current``. The
/// fields added after Android 11 are written from:
///
/// | Release | Fields |
/// |---|---|
/// | Android 12 | `privateFlagsExt`, `overlayPaths`, `dataExtractionRulesRes`, `memtagMode`, `nativeHeapZeroInitialized`, `requestRawExternalStorageAccess` |
/// | Android 13 | `createTimestamp`, `appClassNamesByProcess`, `localeConfigRes`, `knownActivityEmbeddingCerts` |
/// | Android 15 | `optionalSharedLibraryInfos`, `allowCrossUidActivitySwitchFromBelow` |
/// | Android 16 | `pageSizeAppCompatFlags` |
///
/// An application is written behind a squashing marker: `0` and the fields,
/// or the distance back to the same application written earlier in the
/// parcel. ``PackageInfo`` turns squashing on, so the applications of its
/// components refer back to its own; elsewhere an application is always
/// written whole, and a back-reference cannot be read.
public struct ApplicationInfo: BinderParcelable, Equatable, Sendable {

    /// The fields shared with other manifest items.
    public var item: PackageItemInfo

    public var taskAffinity: String?
    public var permission: String?
    public var processName: String?
    public var className: String?
    public var theme: Int32 = 0

    /// `FLAG_*` bits.
    public var flags: Int32 = 0

    /// `PRIVATE_FLAG_*` bits.
    public var privateFlags: Int32 = 0

    /// `PRIVATE_FLAG_EXT_*` bits.
    public var privateFlagsExt: Int32 = 0

    public var requiresSmallestWidthDp: Int32 = 0
    public var compatibleWidthLimitDp: Int32 = 0
    public var largestWidthLimitDp: Int32 = 0

    /// The storage volume the application is installed on.
    public var storageUuid: ParcelUuid?

    public var scanSourceDir: String?
    public var scanPublicSourceDir: String?
    public var sourceDir: String?
    public var publicSourceDir: String?
    public var splitNames: [String?]?
    public var splitSourceDirs: [String?]?
    public var splitPublicSourceDirs: [String?]?

    /// The split dependencies, by split index: `SparseArray<int[]>` values as
    /// `Parcel.writeValue` writes them.
    public var splitDependencies: [Int32: Bundle.Value]?

    public var nativeLibraryDir: String?
    public var secondaryNativeLibraryDir: String?
    public var nativeLibraryRootDir: String?
    public var nativeLibraryRootRequiresIsa = false
    public var primaryCpuAbi: String?
    public var secondaryCpuAbi: String?
    public var resourceDirs: [String?]?
    public var overlayPaths: [String?]?
    public var seInfo: String?
    public var seInfoUser: String?
    public var sharedLibraryFiles: [String?]?

    /// The shared libraries that the application uses, when requested.
    public var sharedLibraryInfos: [SharedLibraryInfo]?

    /// Those of ``sharedLibraryInfos`` that it can do without. Android 15 and
    /// later.
    public var optionalSharedLibraryInfos: [SharedLibraryInfo]?
    public var dataDir: String?
    public var deviceProtectedDataDir: String?
    public var credentialProtectedDataDir: String?

    /// The Linux user ID the application runs as.
    public var uid: Int32 = 0

    public var minSdkVersion: Int32 = 0
    public var targetSdkVersion: Int32 = 0
    public var longVersionCode: Int64 = 0
    public var enabled = true

    /// `COMPONENT_ENABLED_STATE_*`.
    public var enabledSetting: Int32 = 0

    public var installLocation: Int32 = -1
    public var manageSpaceActivityName: String?
    public var backupAgentName: String?
    public var descriptionRes: Int32 = 0
    public var uiOptions: Int32 = 0
    public var fullBackupContent: Int32 = 0
    public var dataExtractionRulesRes: Int32 = 0
    public var crossProfile = false
    public var networkSecurityConfigRes: Int32 = 0

    /// `CATEGORY_*`, or `-1` for none.
    public var category: Int32 = -1

    public var targetSandboxVersion: Int32 = 0
    public var classLoaderName: String?
    public var splitClassLoaderNames: [String?]?
    public var compileSdkVersion: Int32 = 0
    public var compileSdkVersionCodename: String?
    public var appComponentFactory: String?
    public var iconRes: Int32 = 0
    public var roundIconRes: Int32 = 0
    public var hiddenApiPolicy: Int32 = -1
    public var hiddenUntilInstalled = false
    public var zygotePreloadName: String?
    public var gwpAsanMode: Int32 = -1
    public var memtagMode: Int32 = -1
    public var nativeHeapZeroInitialized: Int32 = -1

    /// `requestRawExternalStorageAccess`, or `nil` when not declared.
    public var requestRawExternalStorageAccess: Bool?

    public var createTimestamp: Int64 = 0

    /// Application class names by process name.
    public var appClassNamesByProcess: [String: String]?

    public var localeConfigRes: Int32 = 0
    public var allowCrossUidActivitySwitchFromBelow = true
    public var pageSizeAppCompatFlags: Int32 = 0

    /// Signing certificate digests allowed to embed the application's
    /// activities.
    public var knownActivityEmbeddingCerts: [String?]?

    public init(_ item: PackageItemInfo = PackageItemInfo()) {
        self.item = item
    }

    /// `Parcel.readSquashed`: `0` and the fields, or the distance back from
    /// here to an application read earlier in the same ``PackageInfo``.
    public init(from reader: inout Parcel.Reader) throws {
        let marker = try reader.readInt32()
        let position = reader.offset
        guard marker == 0 else {
            guard let first = Squashing.reading?.applications[position - Int(marker)] else {
                throw ParcelError.invalidLength(marker)
            }
            self = first
            return
        }
        try self.init(fieldsFrom: &reader)
        Squashing.reading?.applications[position] = self
    }

    /// `Parcel.maybeWriteSquashed`: inside a ``PackageInfo``, an application
    /// equal to one already written is written as the distance back to it.
    public func write(to parcel: inout Parcel) throws {
        if let scope = Squashing.writing {
            if let first = scope.applications.first(where: { $0.application == self }) {
                parcel.append(Int32(parcel.bytes.count - first.position + 4))
                return
            }
            parcel.append(Int32(0))
            scope.applications.append((self, parcel.bytes.count))
        } else {
            parcel.append(Int32(0))
        }
        try writeFields(to: &parcel)
    }

    private init(fieldsFrom reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(try PackageItemInfo(from: &reader))
        taskAffinity = try reader.readString8()
        permission = try reader.readString8()
        processName = try reader.readString8()
        className = try reader.readString8()
        theme = try reader.readInt32()
        flags = try reader.readInt32()
        privateFlags = try reader.readInt32()
        if release >= .android12 { privateFlagsExt = try reader.readInt32() }
        requiresSmallestWidthDp = try reader.readInt32()
        compatibleWidthLimitDp = try reader.readInt32()
        largestWidthLimitDp = try reader.readInt32()
        storageUuid = try reader.readPresent(ParcelUuid.self)
        scanSourceDir = try reader.readString8()
        scanPublicSourceDir = try reader.readString8()
        sourceDir = try reader.readString8()
        publicSourceDir = try reader.readString8()
        splitNames = try reader.readString8Array()
        splitSourceDirs = try reader.readString8Array()
        splitPublicSourceDirs = try reader.readString8Array()
        splitDependencies = try reader.readSparseArray()
        nativeLibraryDir = try reader.readString8()
        secondaryNativeLibraryDir = try reader.readString8()
        nativeLibraryRootDir = try reader.readString8()
        nativeLibraryRootRequiresIsa = try reader.readBool()
        primaryCpuAbi = try reader.readString8()
        secondaryCpuAbi = try reader.readString8()
        resourceDirs = try reader.readString8Array()
        if release >= .android12 { overlayPaths = try reader.readString8Array() }
        seInfo = try reader.readString8()
        seInfoUser = try reader.readString8()
        sharedLibraryFiles = try reader.readString8Array()
        sharedLibraryInfos = try reader.readTypedArray(SharedLibraryInfo.self)
        if release >= .android15 { optionalSharedLibraryInfos = try reader.readTypedArray(SharedLibraryInfo.self) }
        dataDir = try reader.readString8()
        deviceProtectedDataDir = try reader.readString8()
        credentialProtectedDataDir = try reader.readString8()
        uid = try reader.readInt32()
        minSdkVersion = try reader.readInt32()
        targetSdkVersion = try reader.readInt32()
        longVersionCode = try reader.readInt64()
        enabled = try reader.readBool()
        enabledSetting = try reader.readInt32()
        installLocation = try reader.readInt32()
        manageSpaceActivityName = try reader.readString8()
        backupAgentName = try reader.readString8()
        descriptionRes = try reader.readInt32()
        uiOptions = try reader.readInt32()
        fullBackupContent = try reader.readInt32()
        if release >= .android12 { dataExtractionRulesRes = try reader.readInt32() }
        crossProfile = try reader.readBool()
        networkSecurityConfigRes = try reader.readInt32()
        category = try reader.readInt32()
        targetSandboxVersion = try reader.readInt32()
        classLoaderName = try reader.readString8()
        splitClassLoaderNames = try reader.readString8Array()
        compileSdkVersion = try reader.readInt32()
        compileSdkVersionCodename = try reader.readString8()
        appComponentFactory = try reader.readString8()
        iconRes = try reader.readInt32()
        roundIconRes = try reader.readInt32()
        hiddenApiPolicy = try reader.readInt32()
        hiddenUntilInstalled = try reader.readBool()
        zygotePreloadName = try reader.readString8()
        gwpAsanMode = try reader.readInt32()
        if release >= .android12 { memtagMode = try reader.readInt32() }
        if release >= .android12 { nativeHeapZeroInitialized = try reader.readInt32() }
        if release >= .android12 { requestRawExternalStorageAccess = try Self.readOptionalBool(from: &reader) }
        if release >= .android13 { createTimestamp = try reader.readInt64() }
        let classNameCount = release >= .android13 ? try reader.readInt32() : 0
        if classNameCount > 0 {
            var names: [String: String] = [:]
            for _ in 0 ..< classNameCount {
                guard let process = try reader.readString(), let name = try reader.readString() else {
                    throw ParcelError.invalidLength(-1)
                }
                names[process] = name
            }
            appClassNamesByProcess = names
        }
        if release >= .android13 { localeConfigRes = try reader.readInt32() }
        if release >= .android15 { allowCrossUidActivitySwitchFromBelow = try reader.readBool() }
        if release >= .android16 { pageSizeAppCompatFlags = try reader.readInt32() }
        if release >= .android13 { knownActivityEmbeddingCerts = try reader.readStringArray() }
    }

    private func writeFields(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try item.write(to: &parcel)
        parcel.appendString8(taskAffinity)
        parcel.appendString8(permission)
        parcel.appendString8(processName)
        parcel.appendString8(className)
        parcel.append(theme)
        parcel.append(flags)
        parcel.append(privateFlags)
        if release >= .android12 { parcel.append(privateFlagsExt) }
        parcel.append(requiresSmallestWidthDp)
        parcel.append(compatibleWidthLimitDp)
        parcel.append(largestWidthLimitDp)
        try parcel.appendPresent(storageUuid)
        parcel.appendString8(scanSourceDir)
        parcel.appendString8(scanPublicSourceDir)
        parcel.appendString8(sourceDir)
        parcel.appendString8(publicSourceDir)
        parcel.appendString8Array(splitNames)
        parcel.appendString8Array(splitSourceDirs)
        parcel.appendString8Array(splitPublicSourceDirs)
        try parcel.appendSparseArray(splitDependencies)
        parcel.appendString8(nativeLibraryDir)
        parcel.appendString8(secondaryNativeLibraryDir)
        parcel.appendString8(nativeLibraryRootDir)
        parcel.append(nativeLibraryRootRequiresIsa)
        parcel.appendString8(primaryCpuAbi)
        parcel.appendString8(secondaryCpuAbi)
        parcel.appendString8Array(resourceDirs)
        if release >= .android12 { parcel.appendString8Array(overlayPaths) }
        parcel.appendString8(seInfo)
        parcel.appendString8(seInfoUser)
        parcel.appendString8Array(sharedLibraryFiles)
        try parcel.appendTypedArray(sharedLibraryInfos)
        if release >= .android15 { try parcel.appendTypedArray(optionalSharedLibraryInfos) }
        parcel.appendString8(dataDir)
        parcel.appendString8(deviceProtectedDataDir)
        parcel.appendString8(credentialProtectedDataDir)
        parcel.append(uid)
        parcel.append(minSdkVersion)
        parcel.append(targetSdkVersion)
        parcel.append(longVersionCode)
        parcel.append(enabled)
        parcel.append(enabledSetting)
        parcel.append(installLocation)
        parcel.appendString8(manageSpaceActivityName)
        parcel.appendString8(backupAgentName)
        parcel.append(descriptionRes)
        parcel.append(uiOptions)
        parcel.append(fullBackupContent)
        if release >= .android12 { parcel.append(dataExtractionRulesRes) }
        parcel.append(crossProfile)
        parcel.append(networkSecurityConfigRes)
        parcel.append(category)
        parcel.append(targetSandboxVersion)
        parcel.appendString8(classLoaderName)
        parcel.appendString8Array(splitClassLoaderNames)
        parcel.append(compileSdkVersion)
        parcel.appendString8(compileSdkVersionCodename)
        parcel.appendString8(appComponentFactory)
        parcel.append(iconRes)
        parcel.append(roundIconRes)
        parcel.append(hiddenApiPolicy)
        parcel.append(hiddenUntilInstalled)
        parcel.appendString8(zygotePreloadName)
        parcel.append(gwpAsanMode)
        if release >= .android12 { parcel.append(memtagMode) }
        if release >= .android12 { parcel.append(nativeHeapZeroInitialized) }
        if release >= .android12 { Self.writeOptionalBool(requestRawExternalStorageAccess, to: &parcel) }
        if release >= .android13 { parcel.append(createTimestamp) }
        if release >= .android13 {
            let names = appClassNamesByProcess ?? [:]
            parcel.append(Int32(names.count))
            for process in names.keys.sorted() {
                parcel.append(process)
                parcel.append(names[process]!)
            }
        }
        if release >= .android13 { parcel.append(localeConfigRes) }
        if release >= .android15 { parcel.append(allowCrossUidActivitySwitchFromBelow) }
        if release >= .android16 { parcel.append(pageSizeAppCompatFlags) }
        if release >= .android13 { parcel.appendStringArray(knownActivityEmbeddingCerts) }
    }

    /// `Parcelling.BuiltIn.ForBoolean`: `1` for null, `0` for false, `-1` for
    /// true.
    static func readOptionalBool(from reader: inout Parcel.Reader) throws -> Bool? {
        switch try reader.readInt32() {
        case 1: return nil
        case 0: return false
        case -1: return true
        case let other: throw ParcelError.invalidLength(other)
        }
    }

    static func writeOptionalBool(_ value: Bool?, to parcel: inout Parcel) {
        parcel.append(Int32(value.map { $0 ? -1 : 0 } ?? 1))
    }
}

/// The applications already read or written while squashing is on, as
/// `Parcel` keeps them, by position.
enum Squashing {

    final class ReadScope: @unchecked Sendable {
        var applications: [Int: ApplicationInfo] = [:]
    }

    final class WriteScope: @unchecked Sendable {
        var applications: [(application: ApplicationInfo, position: Int)] = []
    }

    @TaskLocal static var reading: ReadScope?
    @TaskLocal static var writing: WriteScope?
}
