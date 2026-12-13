import Binder

/// `android.app.usage.StorageStats`: the storage an app or user uses.
///
/// Matches `StorageStats.writeToParcel` for ``AndroidRelease/current``,
/// each size an `int64`:
///
/// | Android | Layout |
/// |---|---|
/// | 11 | the code, data and cache sizes |
/// | 12–14 | adds the external cache size |
/// | 15 | adds the dexopt, reference profile, current profile, APK, library and DM sizes before the external cache size |
/// | 16 | adds the package name as a `String8`, the user and the uid as `int32`s first |
public struct StorageStats: BinderParcelable, Hashable, Sendable {

    /// The package the stats are for. Not written before Android 16.
    public var packageName: String?

    /// The user id. Not written before Android 16.
    public var userHandle: Int32

    /// The app's uid. Not written before Android 16.
    public var uid: Int32

    public var codeBytes: Int64
    public var dataBytes: Int64
    public var cacheBytes: Int64

    /// Not written before Android 15, nor the other sizes down to ``dmBytes``.
    public var dexoptBytes: Int64
    public var refProfBytes: Int64
    public var curProfBytes: Int64
    public var apkBytes: Int64
    public var libBytes: Int64
    public var dmBytes: Int64

    /// Not written before Android 12.
    public var externalCacheBytes: Int64

    public init(
        packageName: String? = nil, userHandle: Int32 = 0, uid: Int32 = 0, codeBytes: Int64 = 0,
        dataBytes: Int64 = 0, cacheBytes: Int64 = 0, dexoptBytes: Int64 = 0, refProfBytes: Int64 = 0,
        curProfBytes: Int64 = 0, apkBytes: Int64 = 0, libBytes: Int64 = 0, dmBytes: Int64 = 0,
        externalCacheBytes: Int64 = 0
    ) {
        self.packageName = packageName
        self.userHandle = userHandle
        self.uid = uid
        self.codeBytes = codeBytes
        self.dataBytes = dataBytes
        self.cacheBytes = cacheBytes
        self.dexoptBytes = dexoptBytes
        self.refProfBytes = refProfBytes
        self.curProfBytes = curProfBytes
        self.apkBytes = apkBytes
        self.libBytes = libBytes
        self.dmBytes = dmBytes
        self.externalCacheBytes = externalCacheBytes
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        if release >= .android16 {
            packageName = try reader.readString8()
            userHandle = try reader.readInt32()
            uid = try reader.readInt32()
        }
        codeBytes = try reader.readInt64()
        dataBytes = try reader.readInt64()
        cacheBytes = try reader.readInt64()
        if release >= .android15 {
            dexoptBytes = try reader.readInt64()
            refProfBytes = try reader.readInt64()
            curProfBytes = try reader.readInt64()
            apkBytes = try reader.readInt64()
            libBytes = try reader.readInt64()
            dmBytes = try reader.readInt64()
        }
        if release >= .android12 { externalCacheBytes = try reader.readInt64() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        if release >= .android16 {
            parcel.appendString8(packageName)
            parcel.append(userHandle)
            parcel.append(uid)
        }
        parcel.append(codeBytes)
        parcel.append(dataBytes)
        parcel.append(cacheBytes)
        if release >= .android15 {
            for size in [dexoptBytes, refProfBytes, curProfBytes, apkBytes, libBytes, dmBytes] { parcel.append(size) }
        }
        if release >= .android12 { parcel.append(externalCacheBytes) }
    }
}
