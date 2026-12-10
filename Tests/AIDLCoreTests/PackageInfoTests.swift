@testable import AndroidFramework
import Binder
import Testing

/// `PackageInfo` and the types inside it, as Android 16 writes them.
@Suite struct PackageInfoTests {

    private func roundTrip<Value: BinderParcelable & Equatable>(_ value: Value) throws {
        var parcel = Parcel()
        try value.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try Value(from: &reader) == value)
        #expect(reader.isAtEnd)
    }

    private var application: ApplicationInfo {
        var info = ApplicationInfo(PackageItemInfo(name: "com.example.App", packageName: "com.example"))
        info.sourceDir = "/data/app/com.example/base.apk"
        info.uid = 10_123
        info.targetSdkVersion = 36
        return info
    }

    private func activity(_ name: String, application: ApplicationInfo) -> ActivityInfo {
        ActivityInfo(ComponentInfo(PackageItemInfo(name: name, packageName: "com.example"), applicationInfo: application))
    }

    private var package: PackageInfo {
        var info = PackageInfo(packageName: "com.example")
        info.longVersionCode = 5 << 32 | 7
        info.versionName = "1.0"
        info.applicationInfo = application
        info.firstInstallTime = 1_700_000_000_000
        info.gids = [3003]
        info.activities = [activity("com.example.Main", application: application), activity("com.example.Settings", application: application)]
        info.services = [ServiceInfo(ComponentInfo(PackageItemInfo(name: "com.example.Sync"), applicationInfo: application))]
        var permission = PermissionInfo(PackageItemInfo(name: "com.example.READ", packageName: "com.example"))
        permission.protectionLevel = 2
        permission.knownCerts = ["AB:CD"]
        info.permissions = [permission]
        var instrumentation = InstrumentationInfo(PackageItemInfo(name: "com.example.Runner"))
        instrumentation.targetPackage = "com.example"
        instrumentation.splitDependencies = [1: .intArray([0])]
        info.instrumentation = [instrumentation]
        info.requestedPermissions = ["android.permission.INTERNET"]
        info.requestedPermissionsFlags = [3]
        info.signatures = [Signature([0x30, 0x82, 0x01])]
        var configuration = ConfigurationInfo()
        configuration.reqGlEsVersion = 0x0003_0000
        info.configPreferences = [configuration]
        info.reqFeatures = [FeatureInfo(name: "android.hardware.camera", flags: 1)]
        info.featureGroups = [FeatureGroupInfo([FeatureInfo(name: "android.hardware.wifi")])]
        info.attributions = [Attribution(tag: "sync", label: 0x7f01_0002)]
        info.signingInfo = SigningInfo(.init(
            signatures: [Signature([1, 2, 3])], signatureSchemeVersion: 3,
            publicKeys: [.lengthPrefixed(type: 21, bytes: [0xAC, 0xED, 0, 5])],
            pastSigningCertificates: [Signature([4, 5])]
        ))
        info.apexPackageName = "com.android.example"
        return info
    }

    @Test func roundTripsEveryField() throws {
        try roundTrip(package)
        try roundTrip(PackageInfo())
        #expect(package.versionCodeMajor == 5 && package.versionCode == 7)
    }

    @Test func squashesComponentApplications() throws {
        var parcel = Parcel()
        try package.write(to: &parcel)
        // The application appears once in full; the three components refer
        // back to it.
        let path = Array("/data/app/com.example/base.apk".utf8)
        let copies = (0 ... parcel.bytes.count - path.count).filter { Array(parcel.bytes[$0 ..< $0 + path.count]) == path }
        #expect(copies.count == 1)
        var reader = parcel.reader()
        let decoded = try PackageInfo(from: &reader)
        #expect(decoded.activities?.map(\.component.applicationInfo) == [application, application])
        #expect(decoded.services?.first?.component.applicationInfo == application)
    }

    @Test func backReferenceMatchesJava() throws {
        // `maybeWriteSquashed` writes the distance from just past the marker
        // to the first copy's fields: `pos - firstPos + 4`.
        var parcel = Parcel()
        let scope = Squashing.WriteScope()
        try Squashing.$writing.withValue(scope) {
            try application.write(to: &parcel)
            try application.write(to: &parcel)
        }
        var single = Parcel()
        try application.write(to: &single)
        let size = single.bytes.count  // marker and fields
        let reader = try Squashing.$reading.withValue(Squashing.ReadScope()) { () throws -> Parcel.Reader in
            var reader = parcel.reader()
            let first = try ApplicationInfo(from: &reader)
            var peek = reader
            let marker = try peek.readInt32()
            let second = try ApplicationInfo(from: &reader)
            #expect(first == application && second == application)
            #expect(marker == Int32(size))
            return reader
        }
        #expect(reader.isAtEnd)
    }

    @Test func differentApplicationsAreWrittenWhole() throws {
        var other = application
        other.uid = 1000
        var info = package
        info.activities = [activity("com.example.Main", application: other)]
        try roundTrip(info)
    }

    @Test func backReferenceOutsidePackageInfoIsRejected() throws {
        var parcel = Parcel()
        parcel.append(Int32(64))
        var reader = parcel.reader()
        #expect(throws: ParcelError.invalidLength(64)) { try ApplicationInfo(from: &reader) }
    }

    @Test func signingInfoMatchesJava() throws {
        var parcel = Parcel()
        try SigningInfo().write(to: &parcel)
        #expect(parcel.bytes == [1, 0, 0, 0])  // UNKNOWN
        try roundTrip(SigningInfo())
        var signature = Parcel()
        try Signature([1, 2, 3, 4, 5]).write(to: &signature)
        var expected = Parcel()
        expected.append(bytes: [1, 2, 3, 4, 5])
        #expect(signature.bytes == expected.bytes)
    }

    @Test func slicesOfPackageInfoUseTheRetriever() async throws {
        let packages = (0 ..< 120).map { index -> PackageInfo in
            var info = package
            info.packageName = "com.example.\(index)"
            return info
        }
        var parcel = Parcel()
        try ParceledListSlice(packages).write(to: &parcel)
        #expect(parcel.objectOffsets.count == 1)
        var reader = parcel.reader()
        let slice = try ParceledListSlice(from: &reader)
        #expect(try await slice.elements(as: PackageInfo.self) == packages)
    }
}
