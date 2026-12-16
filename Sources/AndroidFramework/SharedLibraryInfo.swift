import Binder

/// `android.content.pm.SharedLibraryInfo`: a library that apps can use without
/// including it.
///
/// Matches `SharedLibraryInfo.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Adds |
/// |---|---|
/// | 12 | ``isNative`` |
/// | 15 | ``optionalDependentPackages`` |
/// | 16 | ``certificateDigests`` |
public struct SharedLibraryInfo: BinderParcelable, Equatable, Sendable {

    /// The file, or `nil` if it is in a package.
    public var path: String?

    /// The package it is in, if any.
    public var packageName: String?

    /// The files of a library in a package.
    public var codePaths: [String]?

    public var name: String?

    /// `-1` when it has none.
    public var version: Int64

    /// `TYPE_BUILTIN` (`0`), `TYPE_DYNAMIC` (`1`), `TYPE_STATIC` (`2`) or
    /// `TYPE_SDK_PACKAGE` (`3`).
    public var type: Int32

    public var declaringPackage: VersionedPackage?

    /// The packages that use it.
    public var dependentPackages: [VersionedPackage]?

    /// The libraries it uses.
    public var dependencies: [SharedLibraryInfo]?

    /// A library of native code. Android 12 and later.
    public var isNative = false

    /// Those of ``dependentPackages`` that can do without it. Android 15 and
    /// later.
    public var optionalDependentPackages: [VersionedPackage] = []

    /// Of the certificates that signed it. Android 16 and later.
    public var certificateDigests: [String]?

    public init(name: String, version: Int64 = -1, type: Int32, declaringPackage: VersionedPackage) {
        self.name = name
        self.version = version
        self.type = type
        self.declaringPackage = declaringPackage
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        path = try reader.readString8()
        packageName = try reader.readString8()
        if try reader.readBool() { codePaths = try reader.readString8Array()?.compactMap { $0 } }
        name = try reader.readString8()
        version = try reader.readInt64()
        type = try reader.readInt32()
        declaringPackage = try reader.readParcelable(VersionedPackage.self)
        dependentPackages = try reader.readParcelableList(VersionedPackage.self)
        dependencies = try Nesting.deeper(&reader) { try $0.readTypedArray(SharedLibraryInfo.self) }
        if release >= .android12 { isNative = try reader.readBool() }
        if release >= .android15 {
            optionalDependentPackages = try reader.readParcelableArray(VersionedPackage.self) ?? []
        }
        if release >= .android16 { certificateDigests = try reader.readStringArray()?.compactMap { $0 } }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendString8(path)
        parcel.appendString8(packageName)
        parcel.append(codePaths != nil)
        if let codePaths { parcel.appendString8Array(codePaths) }
        parcel.appendString8(name)
        parcel.append(version)
        parcel.append(type)
        try parcel.appendParcelable(declaringPackage)
        try parcel.appendParcelableList(dependentPackages)
        try parcel.appendTypedArray(dependencies)
        if release >= .android12 { parcel.append(isNative) }
        // `writeParcelableList` writes the same as `writeParcelableArray`.
        if release >= .android15 { try parcel.appendParcelableArray(optionalDependentPackages) }
        if release >= .android16 { parcel.appendStringArray(certificateDigests) }
    }
}
