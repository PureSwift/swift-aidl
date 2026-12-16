import Binder

/// `android.hardware.location.HubInfo`: a context hub, or a hub of the
/// device's vendor.
///
/// Matches `HubInfo.writeToParcel`, from Android 16, which added it: the ID,
/// the type of hub, then the hub.
public struct HubInfo: BinderParcelable, Hashable, Sendable {

    public var id: Int64
    public var hub: Hub

    public init(id: Int64, hub: Hub) {
        self.id = id
        self.hub = hub
    }

    public enum Hub: Hashable, Sendable {

        /// `HubInfo.TYPE_CONTEXT_HUB`.
        case contextHub(ContextHubInfo)

        /// `HubInfo.TYPE_VENDOR_HUB`.
        case vendorHub(VendorHubInfo)
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readInt64()
        switch try reader.readInt32() {
        case 0: hub = .contextHub(try ContextHubInfo(from: &reader))
        case 1: hub = .vendorHub(try VendorHubInfo(from: &reader))
        case let type: throw ParcelError.invalidLength(type)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        switch hub {
        case .contextHub(let info):
            parcel.append(Int32(0))
            try info.write(to: &parcel)
        case .vendorHub(let info):
            parcel.append(Int32(1))
            try info.write(to: &parcel)
        }
    }
}

/// `android.hardware.location.VendorHubInfo`: a hub of the device's vendor.
///
/// Matches `VendorHubInfo.writeToParcel`, from Android 16, which added it:
/// the name, the version, then a `ParcelableHolder`.
public struct VendorHubInfo: BinderParcelable, Hashable, Sendable {

    public var name: String?
    public var version: Int32

    /// What the vendor adds, as it is in the parcel: the name of a class, then
    /// its fields. Empty for nothing. Binders and file descriptors in it are
    /// not kept.
    public var extendedInfo: [UInt8]

    /// How stable the class in ``extendedInfo`` is:
    /// `Parcelable.PARCELABLE_STABILITY_*`.
    public var extendedInfoStability: Int32 = 0

    public init(name: String?, version: Int32, extendedInfo: [UInt8] = []) {
        self.name = name
        self.version = version
        self.extendedInfo = extendedInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        name = try reader.readString()
        version = try reader.readInt32()
        extendedInfoStability = try reader.readInt32()
        let size = try reader.readInt32()
        guard size >= 0 else { throw ParcelError.invalidLength(size) }
        extendedInfo = Array(try reader.read(count: Int(size)))
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(name)
        parcel.append(version)
        parcel.append(extendedInfoStability)
        parcel.append(Int32(extendedInfo.count))
        parcel.appendRaw(extendedInfo)
    }
}
