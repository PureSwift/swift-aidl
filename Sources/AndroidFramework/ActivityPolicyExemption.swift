import Binder

/// `android.companion.virtual.ActivityPolicyExemption`: an activity or
/// package that a virtual device treats unlike its activity policy says.
/// Added in Android 16.
///
/// Matches `ActivityPolicyExemption.writeToParcel` in Android 16: the
/// component with `writeTypedObject`, the package name as a `String8`, then
/// the display id as an `int32`.
public struct ActivityPolicyExemption: BinderParcelable, Hashable, Sendable {

    /// Set this or ``packageName``, not both.
    public var componentName: ComponentName?
    public var packageName: String?

    /// The display it applies to, or `Display.INVALID_DISPLAY` (`-1`) for all
    /// of the device's.
    public var displayId: Int32

    public init(componentName: ComponentName? = nil, packageName: String? = nil, displayId: Int32 = -1) {
        self.componentName = componentName
        self.packageName = packageName
        self.displayId = displayId
    }

    public init(from reader: inout Parcel.Reader) throws {
        componentName = try reader.readPresent(ComponentName.self)
        packageName = try reader.readString8()
        displayId = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(componentName)
        parcel.appendString8(packageName)
        parcel.append(displayId)
    }
}
