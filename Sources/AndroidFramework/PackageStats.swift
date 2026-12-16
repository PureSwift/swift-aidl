import Binder

/// `android.content.pm.PackageStats`: the space that an app takes, in bytes.
///
/// Matches `PackageStats.writeToParcel` for ``AndroidRelease/current``.
/// Android 15 adds the parts of ``codeSize``.
public struct PackageStats: BinderParcelable, Hashable, Sendable {

    public var packageName: String?

    /// The user's ID.
    public var userHandle: Int32

    public var codeSize: Int64 = 0
    public var dataSize: Int64 = 0
    public var cacheSize: Int64 = 0

    /// On shared storage, as are the next three.
    public var externalCodeSize: Int64 = 0
    public var externalDataSize: Int64 = 0
    public var externalCacheSize: Int64 = 0
    public var externalMediaSize: Int64 = 0
    public var externalObbSize: Int64 = 0

    /// Android 15 and later, as are the rest.
    public var apkSize: Int64 = 0

    /// Native libraries.
    public var libSize: Int64 = 0

    /// Install-time profiles.
    public var dmSize: Int64 = 0

    /// Compiled code.
    public var dexoptSize: Int64 = 0

    /// The profile being collected, and the one last compiled with.
    public var curProfSize: Int64 = 0
    public var refProfSize: Int64 = 0

    public init(packageName: String, userHandle: Int32) {
        self.packageName = packageName
        self.userHandle = userHandle
    }

    public init(from reader: inout Parcel.Reader) throws {
        packageName = try reader.readString()
        userHandle = try reader.readInt32()
        codeSize = try reader.readInt64()
        dataSize = try reader.readInt64()
        cacheSize = try reader.readInt64()
        externalCodeSize = try reader.readInt64()
        externalDataSize = try reader.readInt64()
        externalCacheSize = try reader.readInt64()
        externalMediaSize = try reader.readInt64()
        externalObbSize = try reader.readInt64()
        guard AndroidRelease.current >= .android15 else { return }
        apkSize = try reader.readInt64()
        libSize = try reader.readInt64()
        dmSize = try reader.readInt64()
        dexoptSize = try reader.readInt64()
        curProfSize = try reader.readInt64()
        refProfSize = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(packageName)
        parcel.append(userHandle)
        for size in [
            codeSize, dataSize, cacheSize, externalCodeSize, externalDataSize, externalCacheSize, externalMediaSize,
            externalObbSize,
        ] { parcel.append(size) }
        guard AndroidRelease.current >= .android15 else { return }
        for size in [apkSize, libSize, dmSize, dexoptSize, curProfSize, refProfSize] { parcel.append(size) }
    }
}
