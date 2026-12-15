import Binder

/// `android.companion.BluetoothDeviceFilter`: which Bluetooth devices an
/// ``AssociationRequest`` offers.
///
/// Matches `BluetoothDeviceFilter.writeToParcel`, unchanged from Android 11
/// through 16: the pattern and address as strings, then the UUIDs and their
/// masks with `writeParcelableList`.
public struct BluetoothDeviceFilter: BinderParcelable, Hashable, Sendable {

    /// A Java regular expression.
    public var namePattern: String?
    public var address: String?

    /// What the device must offer.
    public var serviceUuids: [ParcelUuid?]

    /// Which bits of each of ``serviceUuids`` to compare, or nil for all.
    public var serviceUuidMasks: [ParcelUuid?]

    public init(
        namePattern: String? = nil, address: String? = nil, serviceUuids: [ParcelUuid?] = [],
        serviceUuidMasks: [ParcelUuid?] = []
    ) {
        self.namePattern = namePattern
        self.address = address
        self.serviceUuids = serviceUuids
        self.serviceUuidMasks = serviceUuidMasks
    }

    public init(from reader: inout Parcel.Reader) throws {
        namePattern = try reader.readString()
        address = try reader.readString()
        serviceUuids = try reader.readArray { try $0.readParcelable(ParcelUuid.self) } ?? []
        serviceUuidMasks = try reader.readArray { try $0.readParcelable(ParcelUuid.self) } ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(namePattern)
        parcel.appendOptionalString(address)
        try Self.write(serviceUuids, to: &parcel)
        try Self.write(serviceUuidMasks, to: &parcel)
    }

    private static func write(_ uuids: [ParcelUuid?], to parcel: inout Parcel) throws {
        parcel.append(Int32(uuids.count))
        for uuid in uuids { try parcel.appendParcelable(uuid) }
    }
}
