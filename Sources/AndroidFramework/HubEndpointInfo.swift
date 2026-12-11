import Binder

/// `android.hardware.contexthub.HubEndpointInfo`: an endpoint on a context
/// hub, such as a sensor hub's nanoapp. Android 16 added it.
///
/// Matches `HubEndpointInfo.writeToParcel`: the hub and endpoint IDs as
/// `int64`s, the type, the name, the version, the tag, the required
/// permissions as a string list, then the services as a typed list.
public struct HubEndpointInfo: BinderParcelable, Hashable, Sendable {

    public var hubId: Int64
    public var endpointId: Int64

    /// `TYPE_*`, such as `TYPE_NATIVE` (`2`).
    public var type: Int32

    public var name: String?
    public var version: Int32
    public var tag: String?

    /// Permissions a client needs to talk to the endpoint.
    public var requiredPermissions: [String]

    public var services: [HubServiceInfo]

    public init(
        hubId: Int64, endpointId: Int64, type: Int32, name: String?, version: Int32 = 0, tag: String? = nil,
        requiredPermissions: [String] = [], services: [HubServiceInfo] = []
    ) {
        self.hubId = hubId
        self.endpointId = endpointId
        self.type = type
        self.name = name
        self.version = version
        self.tag = tag
        self.requiredPermissions = requiredPermissions
        self.services = services
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            hubId: try reader.readInt64(), endpointId: try reader.readInt64(), type: try reader.readInt32(),
            name: try reader.readString(), version: try reader.readInt32(), tag: try reader.readString(),
            // `readStringList` and `readTypedList` leave a null list empty.
            requiredPermissions: try reader.readStringArray()?.compactMap { $0 } ?? [],
            services: try reader.readTypedArray(HubServiceInfo.self) ?? []
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(hubId)
        parcel.append(endpointId)
        parcel.append(type)
        parcel.appendOptionalString(name)
        parcel.append(version)
        parcel.appendOptionalString(tag)
        parcel.appendStringArray(requiredPermissions)
        try parcel.appendTypedArray(services)
    }
}

/// `android.hardware.contexthub.HubServiceInfo`: a service a context hub
/// endpoint offers. Android 16 added it.
///
/// Matches `HubServiceInfo.writeToParcel`: the descriptor as a `String16`,
/// the format, then the major and minor versions.
public struct HubServiceInfo: BinderParcelable, Hashable, Sendable {

    /// Names the service, such as `android.hardware.something.IFoo`.
    public var serviceDescriptor: String

    /// `FORMAT_*`, such as `FORMAT_AIDL` (`1`).
    public var format: Int32

    public var majorVersion: Int32
    public var minorVersion: Int32

    public init(serviceDescriptor: String, format: Int32, majorVersion: Int32 = 0, minorVersion: Int32 = 0) {
        self.serviceDescriptor = serviceDescriptor
        self.format = format
        self.majorVersion = majorVersion
        self.minorVersion = minorVersion
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let serviceDescriptor = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.init(
            serviceDescriptor: serviceDescriptor, format: try reader.readInt32(),
            majorVersion: try reader.readInt32(), minorVersion: try reader.readInt32()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(serviceDescriptor)
        parcel.append(format)
        parcel.append(majorVersion)
        parcel.append(minorVersion)
    }
}
