@testable import AndroidFramework
import Binder
import Testing

/// `ResolveInfo` and the package manager types inside it, as Android 16
/// writes them.
@Suite struct ResolveInfoTests {

    private func roundTrip<Value: BinderParcelable & Equatable>(_ value: Value) throws {
        var parcel = Parcel()
        try value.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try Value(from: &reader) == value)
        #expect(reader.isAtEnd)
    }

    private var application: ApplicationInfo {
        var item = PackageItemInfo(name: "com.example.App", packageName: "com.example")
        item.labelRes = 0x7f01_0001
        item.metaData = Bundle(["key": .string("value")])
        var info = ApplicationInfo(item)
        info.processName = "com.example"
        info.flags = 0x0008_be44
        info.storageUuid = ParcelUuid(mostSignificantBits: 1, leastSignificantBits: 2)
        info.sourceDir = "/data/app/com.example/base.apk"
        info.splitNames = ["config.en"]
        info.splitDependencies = [1: .intArray([0])]
        info.uid = 10_123
        info.minSdkVersion = 26
        info.targetSdkVersion = 36
        info.longVersionCode = 1 << 33
        info.requestRawExternalStorageAccess = true
        info.appClassNamesByProcess = ["com.example": "com.example.App"]
        info.knownActivityEmbeddingCerts = ["AB:CD"]
        return info
    }

    private var activity: ActivityInfo {
        var component = ComponentInfo(
            PackageItemInfo(name: "com.example.Main", packageName: "com.example"), applicationInfo: application
        )
        component.exported = true
        component.attributionTags = ["tag"]
        var info = ActivityInfo(component)
        info.launchMode = 2
        info.taskAffinity = "com.example"
        info.windowLayout = ActivityInfo.WindowLayout(width: 400, widthFraction: 0.5, gravity: 17)
        info.maxAspectRatio = 2.5
        return info
    }

    private var filter: IntentFilter {
        var filter = IntentFilter(actions: ["android.intent.action.VIEW"], categories: ["android.intent.category.DEFAULT"])
        filter.dataSchemes = ["https"]
        filter.dataAuthorities = [IntentFilter.AuthorityEntry(host: "*.example.com", port: 443)]
        filter.dataPaths = [PatternMatcher("/items/", type: .prefix)]
        filter.autoVerify = true
        filter.extras = PersistableBundle(["n": .int(1)])
        filter.uriRelativeFilterGroups = [
            IntentFilter.UriRelativeFilterGroup(
                action: 0, filters: [IntentFilter.UriRelativeFilter(uriPart: 1, patternType: 0, filter: "q=1")]
            ),
        ]
        return filter
    }

    @Test func packageItemMatchesJava() throws {
        var item = PackageItemInfo(name: "n", packageName: "p")
        item.nonLocalizedLabel = "Label"
        var parcel = Parcel()
        try item.write(to: &parcel)
        var expected = Parcel()
        expected.appendString8("n")
        expected.appendString8("p")
        expected.append(Int32(0))  // labelRes
        expected.append(Int32(1)); expected.appendString8("Label")  // unstyled CharSequence
        expected.append(Int32(0))  // icon
        expected.append(Int32(0))  // logo
        expected.append(Int32(-1))  // no metaData
        expected.append(Int32(0))  // banner
        expected.append(Int32(-10000))  // showUserIcon
        expected.append(Int32(0))  // isArchived
        #expect(parcel.bytes == expected.bytes)
    }

    @Test func intentFilterMatchesJava() throws {
        var parcel = Parcel()
        try IntentFilter(actions: ["a"], categories: ["c"]).write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(1)); expected.append("a")  // actions
        expected.append(Int32(1)); expected.append(Int32(1)); expected.append("c")  // categories
        for _ in 0 ..< 4 { expected.append(Int32(0)) }  // schemes, static types, types, MIME groups
        for _ in 0 ..< 3 { expected.append(Int32(0)) }  // scheme parts, authorities, paths
        for _ in 0 ..< 6 { expected.append(Int32(0)) }  // priority … order
        expected.append(Int32(0))  // no extras
        expected.append(Int32(0))  // no URI relative filter groups
        #expect(parcel.bytes == expected.bytes)
        try roundTrip(filter)
    }

    @Test func everyComponentKindRoundTrips() throws {
        try roundTrip(application)
        try roundTrip(activity)
        var resolve = ResolveInfo(.activity(activity))
        resolve.filter = filter
        resolve.match = 0x0010_8000
        resolve.nonLocalizedLabel = "Example"
        resolve.resolvePackageName = "com.example"
        resolve.userHandle = 10
        try roundTrip(resolve)
        #expect(resolve.activityInfo == activity && resolve.serviceInfo == nil)

        var service = ServiceInfo(activity.component)
        service.permission = "android.permission.BIND_JOB_SERVICE"
        service.foregroundServiceType = 8
        try roundTrip(ResolveInfo(.service(service)))

        var provider = ProviderInfo(activity.component)
        provider.authority = "com.example.provider"
        provider.grantUriPermissions = true
        provider.uriPermissionPatterns = [PatternMatcher("/files/*", type: .simpleGlob)]
        provider.pathPermissions = [
            PathPermission(PatternMatcher("/secret", type: .literal), readPermission: "r", writePermission: nil),
        ]
        try roundTrip(ResolveInfo(.provider(provider)))
        try roundTrip(ResolveInfo())
    }

    @Test func rejectsSquashedApplications() throws {
        var parcel = Parcel()
        parcel.append(Int32(120))  // back-reference to an earlier application
        var reader = parcel.reader()
        #expect(throws: ParcelError.invalidLength(120)) { try ApplicationInfo(from: &reader) }
    }

    @Test func readsSharedLibraryInfos() throws {
        var parcel = Parcel()
        try application.write(to: &parcel)
        // Find the first shared library list: the `-1` after sharedLibraryFiles.
        var reader = parcel.reader()
        _ = try reader.readInt32()
        _ = try PackageItemInfo(from: &reader)
        for _ in 0 ..< 4 { _ = try reader.readString8() }
        for _ in 0 ..< 7 { _ = try reader.readInt32() }
        _ = try reader.readPresent(ParcelUuid.self)
        for _ in 0 ..< 4 { _ = try reader.readString8() }
        for _ in 0 ..< 3 { _ = try reader.readString8Array() }
        _ = try reader.readArray { reader in (try reader.readInt32(), try AndroidFramework.Bundle.Value(from: &reader)) }
        for _ in 0 ..< 3 { _ = try reader.readString8() }
        _ = try reader.readInt32()
        for _ in 0 ..< 2 { _ = try reader.readString8() }
        for _ in 0 ..< 2 { _ = try reader.readString8Array() }
        for _ in 0 ..< 2 { _ = try reader.readString8() }
        _ = try reader.readString8Array()
        let offset = reader.offset
        #expect(try reader.readInt32() == -1)
        // Put a list of one there instead: the count, a presence marker, and it.
        let library = SharedLibraryInfo(
            name: "library", type: 0, declaringPackage: VersionedPackage(packageName: "android", versionCode: 1)
        )
        var list = Parcel()
        list.append(Int32(1))
        list.append(Int32(1))
        try library.write(to: &list)
        var bytes = parcel.bytes
        bytes.replaceSubrange(offset ..< offset + 4, with: list.bytes)
        var patched = Parcel()
        patched.appendRaw(bytes)
        var patchedReader = patched.reader()
        var expected = application
        expected.sharedLibraryInfos = [library]
        #expect(try ApplicationInfo(from: &patchedReader) == expected)
        #expect(patchedReader.isAtEnd)
    }

    @Test func slicesOfResolveInfoUseTheRetriever() async throws {
        // Each is a few hundred bytes, so a few hundred go past 64 KB.
        let infos = (0 ..< 400).map { index -> ResolveInfo in
            var info = ResolveInfo(.activity(activity))
            info.priority = Int32(index)
            return info
        }
        var parcel = Parcel()
        try ParceledListSlice(infos).write(to: &parcel)
        #expect(parcel.objectOffsets.count == 1)
        var reader = parcel.reader()
        let slice = try ParceledListSlice(from: &reader)
        #expect(slice.elementClassName == "android.content.pm.ResolveInfo")
        #expect(try await slice.elements(as: ResolveInfo.self) == infos)
    }
}
