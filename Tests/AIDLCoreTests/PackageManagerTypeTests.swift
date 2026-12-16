@testable import AndroidFramework
import Binder
import Testing

/// The `android.content.pm` types that stood alone or in `PackageInstaller`
/// and `PackageManager`, against field lists taken from each release's Java
/// `writeToParcel`.
@Suite struct PackageManagerTypeTests {

    /// Writes as `expected` on each release from the one that added the type,
    /// and reads back to what writes the same. On Android 16 it is equal too.
    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, from first: AndroidRelease, sourceLocation: SourceLocation = #_sourceLocation,
        expected: (inout Parcel, AndroidRelease) throws -> Void
    ) throws {
        for release in AndroidRelease.allCases where release >= first {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expectedParcel = Parcel(), parcel = Parcel(), again = Parcel()
                try expected(&expectedParcel, release)
                try value.write(to: &parcel)
                #expect(parcel == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                var reader = expectedParcel.reader()
                let read = try T(from: &reader)
                #expect(reader.isAtEnd, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                try read.write(to: &again)
                #expect(again == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                if release == .android16 { #expect(read == value, sourceLocation: sourceLocation) }
            }
        }
    }

    private static func ints(_ values: Int32..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func longs(_ values: Int64..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    /// Strings, or nulls.
    private static func strings(_ values: String?..., to parcel: inout Parcel) {
        for value in values { parcel.appendOptionalString(value) }
    }

    /// A plain `CharSequence`.
    private static func text(_ string: String?, to parcel: inout Parcel) {
        parcel.append(Int32(1))
        parcel.appendString8(string)
    }

    // MARK: - Packages

    @Test func checksums() throws {
        let checksum = Checksum(type: 8, value: [1, 2, 3])
        func expected(_ p: inout Parcel) { p.append(Int32(8)); p.append(bytes: [1, 2, 3]) }
        try Self.check(checksum, from: .android12) { p, _ in expected(&p) }
        try Self.check(ApkChecksum(checksum: checksum), from: .android12) { p, _ in
            Self.ints(0, 1, to: &p); expected(&p)
        }
        let full = ApkChecksum(
            splitName: "split", checksum: checksum, installerPackageName: "installer", installerCertificate: [4]
        )
        try Self.check(full, from: .android12) { p, _ in
            p.append(Int32(0xD)); p.append("split"); p.append(Int32(1)); expected(&p); p.append("installer")
            p.append(bytes: [4])
        }
    }

    @Test func changedPackages() throws {
        try Self.check(ChangedPackages(sequenceNumber: 3, packageNames: ["b", "a"]), from: .android11) { p, _ in
            Self.ints(3, 2, to: &p); Self.strings("b", "a", to: &p)
        }
    }

    @Test func installSourceInfo() throws {
        var info = InstallSourceInfo(initiatingPackageName: "initiating", installingPackageName: "installing")
        info.originatingPackageName = "originating"; info.updateOwnerPackageName = "owner"; info.packageSource = 2
        try Self.check(info, from: .android11) { p, release in
            Self.strings("initiating", nil, "originating", "installing", to: &p)
            if release >= .android14 { p.appendString8("owner") }
            if release >= .android13 { p.append(Int32(2)) }
        }
    }

    @Test func packageInfoLite() throws {
        var info = PackageInfoLite(packageName: "app")
        info.splitNames = ["split"]; info.versionCode = 1; info.versionCodeMajor = 2; info.baseRevisionCode = 3
        info.splitRevisionCodes = [4]; info.recommendedInstallLocation = 5; info.installLocation = 6
        info.isMultiArch = true
        func expected(_ p: inout Parcel) {
            p.append("app"); p.append(Int32(1)); p.append("split"); Self.ints(1, 2, 3, 1, 4, 5, 6, 1, 0, to: &p)
        }
        try Self.check(info, from: .android11) { p, _ in expected(&p); p.append(Int32(0)) }
        info.verifiers = [VerifierInfo(packageName: "verifier", publicKey: .init(className: "Key", bytes: [7, 8]))]
        try Self.check(info, from: .android11) { p, _ in
            expected(&p); Self.ints(1, 1, 1, to: &p); Self.strings("verifier", "Key", to: &p); p.append(bytes: [7, 8])
        }
    }

    @Test func packageStats() throws {
        var stats = PackageStats(packageName: "app", userHandle: 10)
        stats.codeSize = 1; stats.dataSize = 2; stats.cacheSize = 3; stats.externalCodeSize = 4
        stats.externalDataSize = 5; stats.externalCacheSize = 6; stats.externalMediaSize = 7; stats.externalObbSize = 8
        stats.apkSize = 9; stats.libSize = 10; stats.dmSize = 11; stats.dexoptSize = 12; stats.curProfSize = 13
        stats.refProfSize = 14
        try Self.check(stats, from: .android11) { p, release in
            p.append("app"); p.append(Int32(10)); Self.longs(1, 2, 3, 4, 5, 6, 7, 8, to: &p)
            if release >= .android15 { Self.longs(9, 10, 11, 12, 13, 14, to: &p) }
        }
    }

    @Test func permissionGroupInfo() throws {
        let item = PackageItemInfo(name: "group", packageName: "app")
        var info = PermissionGroupInfo(item: item)
        info.descriptionRes = 1; info.requestRes = 2; info.requestDetailRes = 3; info.backgroundRequestRes = 4
        info.backgroundRequestDetailRes = 5; info.nonLocalizedDescription = "Text"; info.flags = 6; info.priority = 7
        try Self.check(info, from: .android11) { p, _ in
            try item.write(to: &p); Self.ints(1, 2, 3, 4, 5, to: &p); Self.text("Text", to: &p); Self.ints(6, 7, to: &p)
        }
    }

    private static func library() -> SharedLibraryInfo {
        let package = VersionedPackage(packageName: "lib", versionCode: 3)
        var dependency = SharedLibraryInfo(name: "other", type: 0, declaringPackage: package)
        dependency.path = "/other.jar"
        var info = SharedLibraryInfo(name: "name", version: 2, type: 1, declaringPackage: package)
        info.packageName = "lib"; info.codePaths = ["/a.apk", "/b.apk"]; info.dependentPackages = [package]
        info.dependencies = [dependency]; info.isNative = true; info.optionalDependentPackages = [package]
        info.certificateDigests = ["digest"]
        return info
    }

    private static func appendLibrary(to p: inout Parcel, _ release: AndroidRelease) {
        func appendPackage(_ p: inout Parcel) {
            p.append("android.content.pm.VersionedPackage"); p.appendString8("lib"); p.append(Int64(3))
        }
        p.appendString8(nil); p.appendString8("lib"); ints(1, 2, to: &p)
        p.appendString8("/a.apk"); p.appendString8("/b.apk"); p.appendString8("name")
        p.append(Int64(2)); p.append(Int32(1)); appendPackage(&p)
        // One `VAL_PARCELABLE`, with its size from Android 13.
        ints(1, 4, to: &p)
        if release >= .android13 {
            var value = Parcel()
            appendPackage(&value)
            p.append(Int32(value.count))
        }
        appendPackage(&p)
        // The dependency, with null lists.
        ints(1, 1, to: &p); p.appendString8("/other.jar"); p.appendString8(nil); p.append(Int32(0))
        p.appendString8("other"); p.append(Int64(-1)); p.append(Int32(0)); appendPackage(&p); ints(-1, -1, to: &p)
        if release >= .android12 { p.append(Int32(0)) }
        if release >= .android15 { p.append(Int32(0)) }
        if release >= .android16 { p.append(Int32(-1)) }
        // The rest of the library.
        if release >= .android12 { p.append(Int32(1)) }
        if release >= .android15 { p.append(Int32(1)); appendPackage(&p) }
        if release >= .android16 { p.append(Int32(1)); p.append("digest") }
    }

    @Test func sharedLibraryInfo() throws {
        try Self.check(Self.library(), from: .android11) { p, release in Self.appendLibrary(to: &p, release) }
    }

    /// An application that carries its libraries reads back, and differs from
    /// one that does not only by them.
    @Test func applicationSharedLibraries() throws {
        for release in AndroidRelease.allCases {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var library = Parcel(), without = Parcel(), with = Parcel()
                Self.appendLibrary(to: &library, release)
                var info = ApplicationInfo(PackageItemInfo(packageName: "app"))
                try info.write(to: &without)
                info.sharedLibraryInfos = [Self.library()]
                try info.write(to: &with)
                // The count and presence marker, where there was a count of -1.
                #expect(with.count == without.count + 4 + library.count)
                var reader = with.reader()
                let read = try ApplicationInfo(from: &reader)
                #expect(reader.isAtEnd)
                #expect(read.sharedLibraryInfos?.first?.dependencies?.first?.path == "/other.jar")
                #expect(read.optionalSharedLibraryInfos == nil)
                var again = Parcel()
                try read.write(to: &again)
                #expect(again == with)
            }
        }
    }

    @Test func suspendDialogInfo() throws {
        var info = SuspendDialogInfo()
        info.iconRes = 1; info.titleRes = 2; info.title = "Title"; info.messageRes = 3; info.message = "Message"
        info.neutralButtonTextRes = 4; info.neutralButtonText = "Button"; info.neutralButtonAction = 1
        try Self.check(info, from: .android11) { p, release in
            Self.ints(1, 2, to: &p)
            if release >= .android12 { p.append("Title") }
            p.append(Int32(3)); p.append("Message"); p.append(Int32(4))
            if release >= .android12 { p.append("Button") }
            p.append(Int32(1))
        }
    }

    @Test func verifierDeviceIdentity() throws {
        try Self.check(VerifierDeviceIdentity(identity: 7), from: .android11) { p, _ in p.append(Int64(7)) }
    }

    // MARK: - Users

    @Test func launcherUserInfo() throws {
        let config = Bundle(["k": .int(1)])
        let info = LauncherUserInfo(userType: "type", userSerialNumber: 3, userConfig: config)
        try Self.check(info, from: .android15) { p, release in
            p.append("type"); p.append(Int32(3))
            if release >= .android16 { try config.write(to: &p) }
        }
    }

    /// Each field has a value that no neighbor has.
    @Test func userProperties() throws {
        var info = UserProperties(presentProperties: [.showInLauncher, .itemsRestrictedOnHomeScreen])
        info.showInLauncher = 2; info.startsWithParent = true; info.showInSettings = 3; info.showInQuietMode = 4
        info.showInSharingSurfaces = 5; info.inheritDevicePolicy = 6; info.usesParentsContacts = true
        info.crossProfileIntentFilterAccessControl = 10; info.crossProfileIntentResolutionStrategy = 7
        info.isMediaSharedWithParent = true; info.isAuthAlwaysRequiredToDisableQuietMode = true
        info.deletesAppWithParent = true; info.crossProfileContentSharingStrategy = 8; info.profileApiVisibility = 9
        info.areItemsRestrictedOnHomeScreen = true
        try Self.check(info, from: .android14) { p, release in
            p.append(Int64(0x4_0001)); Self.ints(2, 1, 3, to: &p)
            if release >= .android15 { Self.ints(4, 5, to: &p) }
            Self.ints(6, 1, 0, 10, 7, 1, 0, to: &p)
            if release >= .android15 { Self.ints(1, 0, to: &p) }
            p.append(Int32(1))
            if release >= .android15 { Self.ints(0, 8, 9, 1, to: &p) }
        }
    }

    // MARK: - Domains

    @Test func domainVerification() throws {
        try Self.check(DomainOwner(packageName: "app", isOverrideable: true), from: .android12) { p, _ in
            p.append(Int32(2)); p.append("app")
        }
        func appendMap(_ p: inout Parcel) {
            // Inline, two entries, each a `VAL_STRING` and a `VAL_INTEGER`.
            Self.ints(0, 2, 0, to: &p); p.append("a.com"); Self.ints(1, 1, 0, to: &p); p.append("b.com")
            Self.ints(1, 4, to: &p)
        }
        let id = "00000000-0000-0001-0000-000000000002", states: [String: Int32] = ["b.com": 4, "a.com": 1]
        let info = DomainVerificationInfo(identifier: id, packageName: "app", hostStates: states)
        try Self.check(info, from: .android12) { p, _ in Self.strings(id, "app", to: &p); appendMap(&p) }
        let state = DomainVerificationUserState(
            identifier: id, packageName: "app", user: UserHandle(identifier: 10), isLinkHandlingAllowed: true,
            hostStates: states
        )
        try Self.check(state, from: .android12) { p, _ in
            p.append(Int32(8)); Self.strings(id, "app", to: &p); Self.ints(1, 10, to: &p); appendMap(&p)
        }
    }

    /// What Java writes when there are many domains.
    @Test func domainVerificationBlob() throws {
        var map = Parcel(), parcel = Parcel()
        try Map(["a.com": .int(1)]).write(to: &map)
        Self.strings("id", "app", to: &parcel); parcel.append(Int32(1)); parcel.appendBlob(map.bytes)
        var reader = parcel.reader()
        #expect(try DomainVerificationInfo(from: &reader).hostStates == ["a.com": 1])
        #expect(reader.isAtEnd)
    }

    // MARK: - PackageManager

    @Test func property() throws {
        let values: [(PackageManager.Property.Value, Int32, (inout Parcel) -> Void)] = [
            (.boolean(true), 1, { $0.append(Int32(1)) }), (.float(0.5), 2, { $0.appendFloat(0.5) }),
            (.integer(7), 3, { $0.append(Int32(7)) }), (.resource(8), 4, { $0.append(Int32(8)) }),
            (.string("s"), 5, { $0.append("s") }),
        ]
        for (value, type, append) in values {
            let property = PackageManager.Property(name: "name", packageName: "app", className: nil, value: value)
            try Self.check(property, from: .android12) { p, _ in
                p.append("name"); p.append(type); Self.strings("app", nil, to: &p); append(&p)
            }
        }
        var unknown = Parcel()
        unknown.append("name"); unknown.append(Int32(6)); Self.strings("app", nil, to: &unknown)
        var reader = unknown.reader()
        #expect(throws: ParcelError.self) { try PackageManager.Property(from: &reader) }
    }

    @Test func componentEnabledSetting() throws {
        let component = ComponentName(packageName: "p", className: "c")
        let setting = PackageManager.ComponentEnabledSetting(componentName: component, enabledState: 2, enabledFlags: 1)
        try Self.check(setting, from: .android13) { p, _ in
            Self.ints(2, 1, to: &p); Self.strings("p", "c", to: &p); Self.ints(2, 1, to: &p)
        }
        let app = PackageManager.ComponentEnabledSetting(packageName: "p", enabledState: 3)
        try Self.check(app, from: .android13) { p, _ in
            p.append(Int32(1)); p.append("p"); Self.ints(3, 0, to: &p)
        }
    }

    // MARK: - PackageInstaller

    @Test func preapprovalDetails() throws {
        let details = PackageInstaller.PreapprovalDetails(label: "App", localeId: "en_US", packageName: "app")
        try Self.check(details, from: .android14) { p, _ in
            p.append(Int32(0)); Self.text("App", to: &p); p.appendString8("en_US"); p.appendString8("app")
        }
    }

    @Test func sessionInfo() throws {
        var info = PackageInstaller.SessionInfo(sessionId: 1)
        info.userId = 2; info.installerPackageName = "installer"; info.installerAttributionTag = "tag"
        info.resolvedBaseCodePath = "/base.apk"; info.progress = 0.5; info.isSealed = true; info.mode = 3
        info.installReason = 4; info.installScenario = 5; info.sizeBytes = 6; info.appPackageName = "app"
        info.appLabel = "Label"; info.installLocation = 7; info.originatingUri = "https://a"; info.originatingUid = 8
        info.grantedRuntimePermissions = ["granted"]; info.allowedRestrictedPermissions = ["restricted"]
        info.installFlags = 9; info.isStaged = true; info.parentSessionId = 10; info.childSessionIds = [11, 12]
        info.isSessionReady = true; info.sessionErrorCode = 13; info.sessionErrorMessage = "error"
        info.isPreapprovalRequested = true; info.rollbackDataPolicy = 14; info.rollbackLifetimeMillis = 15
        info.rollbackImpactLevel = 16; info.createdMillis = 17; info.requireUserAction = 18; info.installerUid = 19
        info.packageSource = 20; info.isApplicationEnabledSettingPersistent = true; info.pendingUserActionReason = 21
        info.isAutoInstallingDependenciesEnabled = true
        try Self.check(info, from: .android11) { p, release in
            Self.ints(1, 2, to: &p); p.append("installer")
            if release >= .android12 { p.append("tag") }
            p.append("/base.apk"); p.appendFloat(0.5); Self.ints(1, 0, 3, 4, to: &p)
            if release >= .android12 { p.append(Int32(5)) }
            p.append(Int64(6)); Self.strings("app", nil, "Label", to: &p); p.append(Int32(7))
            p.append("android.net.Uri$StringUri"); p.append(Int32(1)); p.appendString8("https://a")
            p.append(Int32(8)); p.appendNullString(); p.append(Int32(1)); p.append("granted"); p.append(Int32(1))
            p.append("restricted"); Self.ints(3, 9, 0, 1, 0, 10, 2, 11, 12, 0, 1, 0, 13, to: &p); p.append("error")
            p.append(Int32(0))
            if release >= .android14 { p.append(Int32(1)) }
            p.append(Int32(14))
            if release >= .android15 { p.append(Int64(15)); p.append(Int32(16)) }
            p.append(Int64(17))
            if release >= .android12 { p.append(Int32(18)) }
            if release >= .android13 { Self.ints(19, 20, to: &p) }
            if release >= .android14 { Self.ints(1, 21, to: &p) }
            if release >= .android16 { p.append(Int32(1)) }
        }
    }
}
