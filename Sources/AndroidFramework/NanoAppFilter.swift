import Binder

/// `android.hardware.location.NanoAppFilter`: which nanoapps to look for.
///
/// Matches `NanoAppFilter.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct NanoAppFilter: BinderParcelable, Hashable, Sendable {

    /// Or `-1` for any.
    public var appId: Int64 = -1

    /// Or `-1` for any.
    public var appVersion: Int32 = -1

    /// How ``appVersion`` is compared: `NanoAppFilter.FLAGS_VERSION_*`, or
    /// `-1` for any version.
    public var versionRestrictionMask: Int32 = -1

    /// The vendor part of the ID, or `-1` for any.
    public var vendorMask: Int64 = -1

    public init(
        appId: Int64 = -1, appVersion: Int32 = -1, versionRestrictionMask: Int32 = -1,
        vendorMask: Int64 = -1
    ) {
        self.appId = appId
        self.appVersion = appVersion
        self.versionRestrictionMask = versionRestrictionMask
        self.vendorMask = vendorMask
    }

    public init(from reader: inout Parcel.Reader) throws {
        appId = try reader.readInt64()
        appVersion = try reader.readInt32()
        versionRestrictionMask = try reader.readInt32()
        vendorMask = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(appId)
        parcel.append(appVersion)
        parcel.append(versionRestrictionMask)
        parcel.append(vendorMask)
    }
}
