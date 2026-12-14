import Binder

/// `android.app.smartspace.SmartspaceConfig`: what a smartspace session is
/// for. Added in Android 12.
///
/// Matches `SmartspaceConfig.writeToParcel`, unchanged from Android 12
/// through 16: the surface as a string, the target count as an `int32`, the
/// package as a string, then the extras as a ``Bundle``.
public struct SmartspaceConfig: BinderParcelable, Equatable, Sendable {

    /// Where the targets show, such as `"lockscreen"`.
    public var uiSurface: String?
    public var smartspaceTargetCount: Int32
    public var packageName: String?
    public var extras: Bundle?

    public init(uiSurface: String?, smartspaceTargetCount: Int32, packageName: String?, extras: Bundle? = nil) {
        self.uiSurface = uiSurface
        self.smartspaceTargetCount = smartspaceTargetCount
        self.packageName = packageName
        self.extras = extras
    }

    public init(from reader: inout Parcel.Reader) throws {
        uiSurface = try reader.readString()
        smartspaceTargetCount = try reader.readInt32()
        packageName = try reader.readString()
        extras = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(uiSurface)
        parcel.append(smartspaceTargetCount)
        parcel.appendOptionalString(packageName)
        try parcel.appendBundle(extras)
    }
}
