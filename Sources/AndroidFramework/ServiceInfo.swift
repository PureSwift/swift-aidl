import Binder

/// `android.content.pm.ServiceInfo`: a service declared in a manifest.
///
/// Matches `ServiceInfo.writeToParcel` as of Android 16.
public struct ServiceInfo: BinderParcelable, Equatable, Sendable {

    /// The fields shared with other components.
    public var component: ComponentInfo

    /// The permission a client needs to use the service.
    public var permission: String?

    /// `FLAG_*` bits.
    public var flags: Int32 = 0

    /// `FOREGROUND_SERVICE_TYPE_*` bits.
    public var foregroundServiceType: Int32 = 0

    public init(_ component: ComponentInfo = ComponentInfo()) {
        self.component = component
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(try ComponentInfo(from: &reader))
        permission = try reader.readString8()
        flags = try reader.readInt32()
        foregroundServiceType = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try component.write(to: &parcel)
        parcel.appendString8(permission)
        parcel.append(flags)
        parcel.append(foregroundServiceType)
    }
}
