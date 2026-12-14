import Binder

/// `android.bluetooth.BluetoothGattService`: a GATT service, with its
/// characteristics and included services.
///
/// Matches `BluetoothGattService.writeToParcel` for ``AndroidRelease/current``:
/// the UUID, the instance id and service type as `int32`s, the
/// characteristics as a typed list of ``BluetoothGattCharacteristic``, then
/// the included services as a typed list of ``BluetoothGattIncludedService``.
///
/// Here and in the other GATT types, the UUID is a ``ParcelUuid`` written
/// with `writeParcelable` before Android 16 and inline from Android 16.
public struct BluetoothGattService: BinderParcelable, Hashable, Sendable {

    /// `SERVICE_TYPE_PRIMARY`.
    public static let typePrimary: Int32 = 0

    /// `SERVICE_TYPE_SECONDARY`.
    public static let typeSecondary: Int32 = 1

    public var uuid: ParcelUuid
    public var instanceId: Int32
    public var serviceType: Int32
    public var characteristics: [BluetoothGattCharacteristic]

    /// The services this one includes, by UUID, instance id and type.
    public var includedServices: [BluetoothGattIncludedService]

    public init(
        uuid: ParcelUuid, instanceId: Int32 = 0, serviceType: Int32 = Self.typePrimary,
        characteristics: [BluetoothGattCharacteristic] = [], includedServices: [BluetoothGattIncludedService] = []
    ) {
        self.uuid = uuid
        self.instanceId = instanceId
        self.serviceType = serviceType
        self.characteristics = characteristics
        self.includedServices = includedServices
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            uuid: try reader.readGattUuid(), instanceId: try reader.readInt32(), serviceType: try reader.readInt32(),
            characteristics: try reader.readTypedArray(BluetoothGattCharacteristic.self) ?? [],
            includedServices: try reader.readTypedArray(BluetoothGattIncludedService.self) ?? []
        )
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendGattUuid(uuid)
        parcel.append(instanceId)
        parcel.append(serviceType)
        try parcel.appendTypedArray(characteristics)
        try parcel.appendTypedArray(includedServices)
    }
}

/// `android.bluetooth.BluetoothGattCharacteristic`: a characteristic of a
/// ``BluetoothGattService``.
///
/// Matches `BluetoothGattCharacteristic.writeToParcel`: the UUID, the
/// instance, properties, permissions, key size and write type as `int32`s,
/// then the descriptors as a typed list of ``BluetoothGattDescriptor``. Its
/// value is not written.
public struct BluetoothGattCharacteristic: BinderParcelable, Hashable, Sendable {

    public var uuid: ParcelUuid
    public var instance: Int32

    /// `PROPERTY_*` bits, such as `PROPERTY_READ` (`0x02`).
    public var properties: Int32

    /// `PERMISSION_*` bits, such as `PERMISSION_READ` (`0x01`).
    public var permissions: Int32
    public var keySize: Int32

    /// `WRITE_TYPE_*`, such as `WRITE_TYPE_DEFAULT` (`2`).
    public var writeType: Int32
    public var descriptors: [BluetoothGattDescriptor]

    public init(
        uuid: ParcelUuid, instance: Int32 = 0, properties: Int32, permissions: Int32, keySize: Int32 = 16,
        writeType: Int32 = 2, descriptors: [BluetoothGattDescriptor] = []
    ) {
        self.uuid = uuid
        self.instance = instance
        self.properties = properties
        self.permissions = permissions
        self.keySize = keySize
        self.writeType = writeType
        self.descriptors = descriptors
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            uuid: try reader.readGattUuid(), instance: try reader.readInt32(), properties: try reader.readInt32(),
            permissions: try reader.readInt32(), keySize: try reader.readInt32(), writeType: try reader.readInt32(),
            descriptors: try reader.readTypedArray(BluetoothGattDescriptor.self) ?? []
        )
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendGattUuid(uuid)
        for value in [instance, properties, permissions, keySize, writeType] { parcel.append(value) }
        try parcel.appendTypedArray(descriptors)
    }
}

/// `android.bluetooth.BluetoothGattDescriptor`: a descriptor of a
/// ``BluetoothGattCharacteristic``.
///
/// Matches `BluetoothGattDescriptor.writeToParcel`: the UUID, then the
/// instance and permissions as `int32`s. Its value is not written.
public struct BluetoothGattDescriptor: BinderParcelable, Hashable, Sendable {

    public var uuid: ParcelUuid
    public var instance: Int32
    public var permissions: Int32

    public init(uuid: ParcelUuid, instance: Int32 = 0, permissions: Int32) {
        self.uuid = uuid
        self.instance = instance
        self.permissions = permissions
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(uuid: try reader.readGattUuid(), instance: try reader.readInt32(), permissions: try reader.readInt32())
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendGattUuid(uuid)
        parcel.append(instance)
        parcel.append(permissions)
    }
}

/// `android.bluetooth.BluetoothGattIncludedService`: a service a
/// ``BluetoothGattService`` includes.
///
/// Matches `BluetoothGattIncludedService.writeToParcel`: the UUID, then the
/// instance id and service type as `int32`s.
public struct BluetoothGattIncludedService: BinderParcelable, Hashable, Sendable {

    public var uuid: ParcelUuid
    public var instanceId: Int32
    public var serviceType: Int32

    public init(uuid: ParcelUuid, instanceId: Int32 = 0, serviceType: Int32 = BluetoothGattService.typePrimary) {
        self.uuid = uuid
        self.instanceId = instanceId
        self.serviceType = serviceType
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(uuid: try reader.readGattUuid(), instanceId: try reader.readInt32(), serviceType: try reader.readInt32())
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendGattUuid(uuid)
        parcel.append(instanceId)
        parcel.append(serviceType)
    }
}

/// Errors reading a GATT type.
public enum BluetoothGattError: Error, Equatable, Sendable {

    /// A null UUID, which Java's reader cannot take.
    case missingUuid
}

extension Parcel {

    /// A GATT UUID: with `writeParcelable` before Android 16, inline from
    /// Android 16.
    fileprivate mutating func appendGattUuid(_ uuid: ParcelUuid) throws {
        if AndroidRelease.current >= .android16 {
            try uuid.write(to: &self)
        } else {
            try appendParcelable(uuid)
        }
    }
}

extension Parcel.Reader {

    fileprivate mutating func readGattUuid() throws -> ParcelUuid {
        guard AndroidRelease.current >= .android16 else {
            guard let uuid = try readParcelable(ParcelUuid.self) else { throw BluetoothGattError.missingUuid }
            return uuid
        }
        return try ParcelUuid(from: &self)
    }
}
