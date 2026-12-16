import Binder

/// `android.hardware.location.NanoAppState`: a nanoapp on a context hub, and
/// whether it runs.
///
/// Matches `NanoAppState.writeToParcel` for ``AndroidRelease/current``.
public struct NanoAppState: BinderParcelable, Hashable, Sendable {

    public var nanoAppId: Int64
    public var nanoAppVersion: Int32
    public var isEnabled: Bool

    /// The Android permissions that an app needs to talk to it. Android 12
    /// and later.
    public var permissions: [String] = []

    /// Android 13 and later.
    public var rpcServices: [NanoAppRpcService] = []

    public init(
        nanoAppId: Int64, nanoAppVersion: Int32, isEnabled: Bool, permissions: [String] = [],
        rpcServices: [NanoAppRpcService] = []
    ) {
        self.nanoAppId = nanoAppId
        self.nanoAppVersion = nanoAppVersion
        self.isEnabled = isEnabled
        self.permissions = permissions
        self.rpcServices = rpcServices
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        nanoAppId = try reader.readInt64()
        nanoAppVersion = try reader.readInt32()
        isEnabled = try reader.readInt32() == 1
        if release >= .android12 { permissions = try reader.readStringArray()?.compactMap { $0 } ?? [] }
        if release >= .android13 { rpcServices = try reader.readParcelableArray(NanoAppRpcService.self) ?? [] }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(nanoAppId)
        parcel.append(nanoAppVersion)
        parcel.append(isEnabled)
        if release >= .android12 { parcel.appendStringArray(permissions) }
        if release >= .android13 { try parcel.appendParcelableArray(rpcServices) }
    }
}

/// `android.hardware.location.NanoAppRpcService`: an RPC service that a
/// nanoapp offers.
///
/// Matches `NanoAppRpcService.writeToParcel`, from Android 13, which added
/// it, through 16.
public struct NanoAppRpcService: JavaParcelable, Hashable {

    public static var javaClassName: String { "android.hardware.location.NanoAppRpcService" }

    public var id: Int64
    public var version: Int32

    public init(id: Int64, version: Int32) {
        self.id = id
        self.version = version
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readInt64()
        version = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        parcel.append(version)
    }
}
