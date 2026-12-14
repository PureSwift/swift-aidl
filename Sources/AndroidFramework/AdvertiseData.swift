import Binder

/// `android.bluetooth.le.AdvertiseData`: the data a Bluetooth LE
/// advertisement or scan response carries.
///
/// Matches `AdvertiseData.writeToParcel` for ``AndroidRelease/current``:
/// the service UUIDs as a typed array of ``ParcelUuid``, from Android 12 the
/// service solicitation UUIDs the same way, from Android 13 the transport
/// discovery data as a typed list, the manufacturer data as a count
/// followed by each id and byte array, the service data as a count
/// followed by each typed ``ParcelUuid`` and byte array, then whether to
/// include the TX power level and the device name, each `writeByte` (an
/// `int32`) set when it is `1`.
public struct AdvertiseData: BinderParcelable, Hashable, Sendable {

    /// Service data for one service.
    public struct ServiceData: Hashable, Sendable {
        public var uuid: ParcelUuid
        public var data: [UInt8]

        public init(uuid: ParcelUuid, data: [UInt8]) {
            self.uuid = uuid
            self.data = data
        }
    }

    public var serviceUuids: [ParcelUuid]

    /// Not written before Android 12.
    public var serviceSolicitationUuids: [ParcelUuid]

    /// Not written before Android 13.
    public var transportDiscoveryData: [TransportDiscoveryData]

    /// Data by manufacturer id. Java keeps a `SparseArray`, written in
    /// ascending id order, as these are.
    public var manufacturerSpecificData: [Int32: [UInt8]]

    /// Java keeps a map and writes it in its order; these are written in
    /// the order given.
    public var serviceData: [ServiceData]
    public var includeTxPowerLevel: Bool
    public var includeDeviceName: Bool

    public init(
        serviceUuids: [ParcelUuid] = [], serviceSolicitationUuids: [ParcelUuid] = [],
        transportDiscoveryData: [TransportDiscoveryData] = [], manufacturerSpecificData: [Int32: [UInt8]] = [:],
        serviceData: [ServiceData] = [], includeTxPowerLevel: Bool = false, includeDeviceName: Bool = false
    ) {
        self.serviceUuids = serviceUuids
        self.serviceSolicitationUuids = serviceSolicitationUuids
        self.transportDiscoveryData = transportDiscoveryData
        self.manufacturerSpecificData = manufacturerSpecificData
        self.serviceData = serviceData
        self.includeTxPowerLevel = includeTxPowerLevel
        self.includeDeviceName = includeDeviceName
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        func uuids() throws -> [ParcelUuid] {
            guard let uuids = try reader.readTypedArray(ParcelUuid.self) else { throw ParcelError.invalidLength(-1) }
            return uuids
        }
        func bytes() throws -> [UInt8] {
            guard let bytes = try reader.readBytes() else { throw ParcelError.invalidLength(-1) }
            return bytes
        }
        self.init(serviceUuids: try uuids())
        if release >= .android12 { serviceSolicitationUuids = try uuids() }
        if release >= .android13 {
            guard let data = try reader.readTypedArray(TransportDiscoveryData.self) else {
                throw ParcelError.invalidLength(-1)
            }
            transportDiscoveryData = data
        }
        let manufacturers = try reader.readInt32()
        for _ in 0..<max(manufacturers, 0) {
            let id = try reader.readInt32()
            manufacturerSpecificData[id] = try bytes()
        }
        let services = try reader.readInt32()
        serviceData = try (0..<max(services, 0)).map { _ in
            guard let uuid = try reader.readPresent(ParcelUuid.self) else { throw ParcelError.invalidLength(-1) }
            return ServiceData(uuid: uuid, data: try bytes())
        }
        includeTxPowerLevel = try reader.readInt32() == 1
        includeDeviceName = try reader.readInt32() == 1
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try parcel.appendTypedArray(serviceUuids)
        if release >= .android12 { try parcel.appendTypedArray(serviceSolicitationUuids) }
        if release >= .android13 { try parcel.appendTypedArray(transportDiscoveryData) }
        parcel.append(Int32(manufacturerSpecificData.count))
        for (id, data) in manufacturerSpecificData.sorted(by: { $0.key < $1.key }) {
            parcel.append(id)
            parcel.append(bytes: data)
        }
        parcel.append(Int32(serviceData.count))
        for service in serviceData {
            try parcel.appendPresent(service.uuid)
            parcel.append(bytes: service.data)
        }
        parcel.append(Int32(includeTxPowerLevel ? 1 : 0))
        parcel.append(Int32(includeDeviceName ? 1 : 0))
    }
}

/// `android.bluetooth.le.TransportDiscoveryData`: Transport Discovery
/// Service data in an advertisement. Added in Android 13.
///
/// Matches `TransportDiscoveryData.writeToParcel`, unchanged from Android 13
/// through 16: the transport data type as an `int32`, then the blocks as a
/// typed list of ``TransportBlock``.
public struct TransportDiscoveryData: BinderParcelable, Hashable, Sendable {

    public var transportDataType: Int32
    public var transportBlocks: [TransportBlock]

    public init(transportDataType: Int32 = 0x01, transportBlocks: [TransportBlock] = []) {
        self.transportDataType = transportDataType
        self.transportBlocks = transportBlocks
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            transportDataType: try reader.readInt32(),
            transportBlocks: try reader.readTypedArray(TransportBlock.self) ?? []
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(transportDataType)
        try parcel.appendTypedArray(transportBlocks)
    }
}

/// `android.bluetooth.le.TransportBlock`: one transport in a
/// ``TransportDiscoveryData``. Added in Android 13.
///
/// Matches `TransportBlock.writeToParcel`, unchanged from Android 13
/// through 16: the organization id and the TDS flags as `int32`s, the data
/// length, then, when there is data, the data as a byte array. Java reads
/// the data only for a positive length, so empty data is written as none.
public struct TransportBlock: BinderParcelable, Hashable, Sendable {

    public var orgId: Int32
    public var tdsFlags: Int32

    /// The transport data; empty for none.
    public var transportData: [UInt8]

    public init(orgId: Int32, tdsFlags: Int32, transportData: [UInt8] = []) {
        self.orgId = orgId
        self.tdsFlags = tdsFlags
        self.transportData = transportData
    }

    public init(from reader: inout Parcel.Reader) throws {
        orgId = try reader.readInt32()
        tdsFlags = try reader.readInt32()
        let length = try reader.readInt32()
        guard length > 0 else {
            transportData = []
            return
        }
        // `readByteArray` into an array of the length, which must match.
        guard let data = try reader.readBytes(), data.count == length else { throw ParcelError.invalidLength(length) }
        transportData = data
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(orgId)
        parcel.append(tdsFlags)
        parcel.append(Int32(transportData.count))
        if !transportData.isEmpty { parcel.append(bytes: transportData) }
    }
}
