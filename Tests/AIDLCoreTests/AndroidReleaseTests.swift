@testable import AndroidFramework
import Binder
import Testing

/// The package manager types and `Intent` follow `AndroidRelease.current`,
/// writing only the fields each release's Java writes.
@Suite struct AndroidReleaseTests {

    private func size(_ value: some BinderParcelable, _ release: AndroidRelease) throws -> Int {
        try AndroidRelease.$scoped.withValue(release) {
            var parcel = Parcel()
            try value.write(to: &parcel)
            return parcel.bytes.count
        }
    }

    /// The bytes each release adds over the one before, for default values,
    /// from the fields its `writeToParcel` added.
    private func expectGrowth(_ value: some BinderParcelable, _ growth: [AndroidRelease: Int]) throws {
        let releases = AndroidRelease.allCases
        for (previous, release) in zip(releases, releases.dropFirst()) {
            #expect(try size(value, release) - size(value, previous) == growth[release, default: 0], "\(release)")
        }
    }

    @Test func releasesByApiLevel() {
        #expect(AndroidRelease(apiLevel: 29) == nil)
        #expect(AndroidRelease(apiLevel: 30) == .android11)
        #expect(AndroidRelease(apiLevel: 32) == .android12L)
        #expect(AndroidRelease(apiLevel: 34) == .android14)
        #expect(AndroidRelease(apiLevel: 40) == .android16)
        #expect(AndroidRelease.current == .android16)
    }

    @Test func applicationInfoGrowth() throws {
        try expectGrowth(ApplicationInfo(), [
            // privateFlagsExt, overlayPaths, dataExtractionRulesRes, memtagMode,
            // nativeHeapZeroInitialized, requestRawExternalStorageAccess
            .android12: 6 * 4,
            // createTimestamp, appClassNamesByProcess, localeConfigRes,
            // knownActivityEmbeddingCerts
            .android13: 8 + 3 * 4,
            // optionalSharedLibraryInfos, allowCrossUidActivitySwitchFromBelow,
            // and PackageItemInfo.isArchived
            .android15: 3 * 4,
            .android16: 4,  // pageSizeAppCompatFlags
        ])
    }

    @Test func componentGrowth() throws {
        // ActivityInfo carries a ComponentInfo, two PackageItemInfos and an
        // ApplicationInfo, so it grows by theirs too.
        let application = [AndroidRelease.android12: 24, .android13: 20, .android15: 12, .android16: 4]
        try expectGrowth(ActivityInfo(), [
            .android12: application[.android12]! + 4,  // attributionTags
            .android13: application[.android13]! + 4,  // knownActivityEmbeddingCerts
            .android14: 4,  // requiredDisplayCategory
            .android15: application[.android15]! + 4 + 4,  // isArchived, requireContentUriPermissionFromCaller
            .android16: application[.android16]!,
        ])
        try expectGrowth(ResolveInfo(), [.android12: 4, .android14: 4])  // isAutoResolutionAllowed, userHandle
        try expectGrowth(IntentFilter(), [.android14: 4, .android15: 4])  // extras, URI relative filter groups
        try expectGrowth(PermissionInfo(), [.android12: 4, .android15: 4])  // knownCerts, isArchived
        // attributions; isActiveApex; archive time and APEX package name
        try expectGrowth(PackageInfo(), [.android12: 4, .android14: 4, .android15: 8 + 4])
    }

    @Test(arguments: AndroidRelease.allCases)
    func everyTypeRoundTrips(_ release: AndroidRelease) throws {
        var application = ApplicationInfo(PackageItemInfo(name: "com.example.App", packageName: "com.example"))
        application.uid = 10_123
        var activity = ActivityInfo(ComponentInfo(PackageItemInfo(name: "com.example.Main"), applicationInfo: application))
        activity.launchMode = 1
        var package = PackageInfo(packageName: "com.example")
        package.applicationInfo = application
        package.activities = [activity]
        package.permissions = [PermissionInfo(PackageItemInfo(name: "com.example.READ"))]
        var resolve = ResolveInfo(.activity(activity))
        resolve.filter = IntentFilter(actions: ["android.intent.action.MAIN"], categories: ["android.intent.category.LAUNCHER"])
        resolve.priority = 5

        try AndroidRelease.$scoped.withValue(release) {
            func check<Value: BinderParcelable & Equatable>(_ value: Value) throws {
                var parcel = Parcel()
                try value.write(to: &parcel)
                var reader = parcel.reader()
                #expect(try Value(from: &reader) == value)
                #expect(reader.isAtEnd)
            }
            try check(package)
            try check(resolve)
        }
    }

    @Test func intentFollowsTheRelease() {
        let pairs: [(AndroidRelease, Intent.Layout)] = [
            (.android11, .android11), (.android12, .android11), (.android12L, .android11), (.android13, .android13),
            (.android14, .android13), (.android15, .android15), (.android16, .android16),
        ]
        for (release, layout) in pairs {
            #expect(Intent.Layout(release) == layout)
            AndroidRelease.$scoped.withValue(release) { #expect(Intent.layout == layout) }
        }
        // An explicit intent layout still wins.
        Intent.Layout.$scoped.withValue(.android13) {
            AndroidRelease.$scoped.withValue(.android16) { #expect(Intent.layout == .android13) }
        }
    }
}
