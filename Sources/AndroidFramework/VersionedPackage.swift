import Binder

/// `android.content.pm.VersionedPackage`: a package name and a version code.
///
/// Matches `VersionedPackage.writeToParcel`: the package name as a UTF-8
/// `String8`, then the long version code.
public struct VersionedPackage: BinderParcelable, Hashable, Sendable {

    public var packageName: String

    /// The long version code, as `getLongVersionCode()` returns it.
    public var versionCode: Int64

    public init(packageName: String, versionCode: Int64) {
        self.packageName = packageName
        self.versionCode = versionCode
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let packageName = try reader.readString8() else { throw ParcelError.invalidLength(-1) }
        self.init(packageName: packageName, versionCode: try reader.readInt64())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(packageName)
        parcel.append(versionCode)
    }
}
