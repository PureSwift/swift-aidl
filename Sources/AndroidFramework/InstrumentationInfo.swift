import Binder

/// `android.content.pm.InstrumentationInfo`: an `<instrumentation>` a package
/// declares, such as a test runner.
///
/// Matches `InstrumentationInfo.writeToParcel` as of Android 16.
public struct InstrumentationInfo: BinderParcelable, Equatable, Sendable {

    /// The fields shared with other manifest items.
    public var item: PackageItemInfo

    /// The package being instrumented.
    public var targetPackage: String?

    /// The target's processes to instrument, separated by commas, or `*`.
    public var targetProcesses: String?

    public var sourceDir: String?
    public var publicSourceDir: String?
    public var splitNames: [String?]?
    public var splitSourceDirs: [String?]?
    public var splitPublicSourceDirs: [String?]?

    /// The split dependencies, by split index, as `Parcel.writeValue` values.
    public var splitDependencies: [Int32: Bundle.Value]?

    public var dataDir: String?
    public var deviceProtectedDataDir: String?
    public var credentialProtectedDataDir: String?
    public var primaryCpuAbi: String?
    public var secondaryCpuAbi: String?
    public var nativeLibraryDir: String?
    public var secondaryNativeLibraryDir: String?
    public var handleProfiling = false
    public var functionalTest = false

    public init(_ item: PackageItemInfo = PackageItemInfo()) {
        self.item = item
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(try PackageItemInfo(from: &reader))
        targetPackage = try reader.readString8()
        targetProcesses = try reader.readString8()
        sourceDir = try reader.readString8()
        publicSourceDir = try reader.readString8()
        splitNames = try reader.readString8Array()
        splitSourceDirs = try reader.readString8Array()
        splitPublicSourceDirs = try reader.readString8Array()
        splitDependencies = try reader.readSparseArray()
        dataDir = try reader.readString8()
        deviceProtectedDataDir = try reader.readString8()
        credentialProtectedDataDir = try reader.readString8()
        primaryCpuAbi = try reader.readString8()
        secondaryCpuAbi = try reader.readString8()
        nativeLibraryDir = try reader.readString8()
        secondaryNativeLibraryDir = try reader.readString8()
        handleProfiling = try reader.readBool()
        functionalTest = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        try item.write(to: &parcel)
        parcel.appendString8(targetPackage)
        parcel.appendString8(targetProcesses)
        parcel.appendString8(sourceDir)
        parcel.appendString8(publicSourceDir)
        parcel.appendString8Array(splitNames)
        parcel.appendString8Array(splitSourceDirs)
        parcel.appendString8Array(splitPublicSourceDirs)
        try parcel.appendSparseArray(splitDependencies)
        parcel.appendString8(dataDir)
        parcel.appendString8(deviceProtectedDataDir)
        parcel.appendString8(credentialProtectedDataDir)
        parcel.appendString8(primaryCpuAbi)
        parcel.appendString8(secondaryCpuAbi)
        parcel.appendString8(nativeLibraryDir)
        parcel.appendString8(secondaryNativeLibraryDir)
        parcel.append(handleProfiling)
        parcel.append(functionalTest)
    }
}
