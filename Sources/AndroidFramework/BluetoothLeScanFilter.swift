import Binder

/// `android.bluetooth.le.ScanFilter`: which Bluetooth LE advertisements a scan
/// reports.
///
/// Matches `ScanFilter.writeToParcel` for ``AndroidRelease/current``: the
/// fields in the order of the properties, each behind a marker for whether it
/// is set. A mask is written only after what it masks. Byte arrays have their
/// length before them as well as in them. UUIDs are written with
/// `writeParcelable` before Android 16, and without the class name from it.
/// Android 12 adds the address type and key, if there is an address, 13 the
/// advertising data, and 14 the transport block filter.
public struct BluetoothLeScanFilter: BinderParcelable, Hashable, Sendable {

    public var deviceName: String?
    public var deviceAddress: String?
    public var serviceUuid: ParcelUuid?

    /// Which bits of ``serviceUuid`` to compare. Like the other masks, not
    /// written without what it masks.
    public var serviceUuidMask: ParcelUuid?
    public var serviceSolicitationUuid: ParcelUuid?
    public var serviceSolicitationUuidMask: ParcelUuid?
    public var serviceDataUuid: ParcelUuid?

    /// Not written without ``serviceDataUuid``.
    public var serviceData: [UInt8]?
    public var serviceDataMask: [UInt8]?

    /// The company id, or `-1`.
    public var manufacturerId: Int32 = -1
    public var manufacturerData: [UInt8]?
    public var manufacturerDataMask: [UInt8]?

    /// `BluetoothDevice.ADDRESS_TYPE_*`. Not written before Android 12 or
    /// without ``deviceAddress``, like ``irk``.
    public var addressType: Int32 = 0

    /// The 16 byte key that resolves the device's private addresses.
    public var irk: [UInt8]?

    /// `ScanRecord.DATA_TYPE_*`, or `-1`. Not written before Android 13, like
    /// the next two.
    public var advertisingDataType: Int32 = -1
    public var advertisingData: [UInt8]?
    public var advertisingDataMask: [UInt8]?

    /// Not written before Android 14.
    public var transportBlockFilter: TransportBlockFilter?

    /// Matches every advertisement.
    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        if try reader.readInt32() != 0 { deviceName = try reader.readString() }
        if try reader.readInt32() != 0 { deviceAddress = try reader.readString() }
        serviceUuid = try Self.readUuid(from: &reader)
        if serviceUuid != nil { serviceUuidMask = try Self.readUuid(from: &reader) }
        serviceSolicitationUuid = try Self.readUuid(from: &reader)
        if serviceSolicitationUuid != nil { serviceSolicitationUuidMask = try Self.readUuid(from: &reader) }
        serviceDataUuid = try Self.readUuid(from: &reader)
        if serviceDataUuid != nil { (serviceData, serviceDataMask) = try reader.readMaskedBytes() }
        manufacturerId = try reader.readInt32()
        (manufacturerData, manufacturerDataMask) = try reader.readMaskedBytes()
        if release >= .android12, deviceAddress != nil {
            addressType = try reader.readInt32()
            if try reader.readInt32() != 0 { irk = try reader.readBytes() }
        }
        if release >= .android13 {
            advertisingDataType = try reader.readInt32()
            (advertisingData, advertisingDataMask) = try reader.readMaskedBytes()
        }
        if release >= .android14, try reader.readInt32() != 0 {
            transportBlockFilter = try reader.readPresent(TransportBlockFilter.self)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        for string in [deviceName, deviceAddress] {
            parcel.append(Int32(string == nil ? 0 : 1))
            if let string { parcel.append(string) }
        }
        try Self.write(serviceUuid, to: &parcel)
        if serviceUuid != nil { try Self.write(serviceUuidMask, to: &parcel) }
        try Self.write(serviceSolicitationUuid, to: &parcel)
        if serviceSolicitationUuid != nil { try Self.write(serviceSolicitationUuidMask, to: &parcel) }
        try Self.write(serviceDataUuid, to: &parcel)
        if serviceDataUuid != nil { parcel.appendMaskedBytes(serviceData, mask: serviceDataMask) }
        parcel.append(manufacturerId)
        parcel.appendMaskedBytes(manufacturerData, mask: manufacturerDataMask)
        if release >= .android12, deviceAddress != nil {
            parcel.append(addressType)
            parcel.append(Int32(irk == nil ? 0 : 1))
            if let irk { parcel.append(bytes: irk) }
        }
        if release >= .android13 {
            parcel.append(advertisingDataType)
            parcel.appendMaskedBytes(advertisingData, mask: advertisingDataMask)
        }
        if release >= .android14 {
            // A marker, then `writeTypedObject`, which writes its own.
            parcel.append(Int32(transportBlockFilter == nil ? 0 : 1))
            if let transportBlockFilter { try parcel.appendPresent(transportBlockFilter) }
        }
    }

    private static func readUuid(from reader: inout Parcel.Reader) throws -> ParcelUuid? {
        guard try reader.readInt32() != 0 else { return nil }
        return AndroidRelease.current >= .android16
            ? try ParcelUuid(from: &reader) : try reader.readParcelable(ParcelUuid.self)
    }

    private static func write(_ uuid: ParcelUuid?, to parcel: inout Parcel) throws {
        parcel.append(Int32(uuid == nil ? 0 : 1))
        guard let uuid else { return }
        if AndroidRelease.current >= .android16 {
            try uuid.write(to: &parcel)
        } else {
            try parcel.appendParcelable(uuid)
        }
    }
}
