import Binder

/// `android.bluetooth.OobData`: what a Bluetooth device gave by other means,
/// such as NFC, to pair with it.
///
/// Matches `OobData.writeToParcel` for ``AndroidRelease/current``. Android 11
/// has only the address, the temporary key, the confirmation hash and the
/// randomizer hash, in that order.
public struct OobData: BinderParcelable, Hashable, Sendable {

    /// Seven bytes: the address, last byte first, then its type.
    public var deviceAddressWithType: [UInt8]?

    /// Sixteen bytes.
    public var confirmationHash: [UInt8]?

    /// Sixteen bytes.
    public var randomizerHash: [UInt8]? = [UInt8](repeating: 0, count: 16)

    /// In UTF-8.
    public var deviceName: [UInt8]? = Array("Bluetooth Device".utf8)

    /// Two bytes: for Bluetooth Classic, the length of the whole of the data.
    public var classicLength: [UInt8]? = [0, 0]

    /// Three bytes.
    public var classOfDevice: [UInt8]? = [0, 0, 0]

    /// `LE_DEVICE_ROLE_*`.
    public var leDeviceRole: Int32 = 0

    /// Sixteen bytes.
    public var leTemporaryKey: [UInt8]? = [UInt8](repeating: 0, count: 16)

    /// Two bytes.
    public var leAppearance: [UInt8]? = [0, 0]

    /// `LE_FLAG_*`.
    public var leFlags: Int32 = 0

    public init(deviceAddressWithType: [UInt8]?, confirmationHash: [UInt8]?) {
        self.deviceAddressWithType = deviceAddressWithType
        self.confirmationHash = confirmationHash
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard AndroidRelease.current >= .android12 else {
            deviceAddressWithType = try reader.readBytes()
            leTemporaryKey = try reader.readBytes()
            confirmationHash = try reader.readBytes()
            randomizerHash = try reader.readBytes()
            return
        }
        deviceAddressWithType = try reader.readBytes()
        confirmationHash = try reader.readBytes()
        randomizerHash = try reader.readBytes()
        deviceName = try reader.readBytes()
        classicLength = try reader.readBytes()
        classOfDevice = try reader.readBytes()
        leDeviceRole = try reader.readInt32()
        leTemporaryKey = try reader.readBytes()
        leAppearance = try reader.readBytes()
        leFlags = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        guard AndroidRelease.current >= .android12 else {
            parcel.appendByteArray(deviceAddressWithType)
            parcel.appendByteArray(leTemporaryKey)
            parcel.appendByteArray(confirmationHash)
            parcel.appendByteArray(randomizerHash)
            return
        }
        parcel.appendByteArray(deviceAddressWithType)
        parcel.appendByteArray(confirmationHash)
        parcel.appendByteArray(randomizerHash)
        parcel.appendByteArray(deviceName)
        parcel.appendByteArray(classicLength)
        parcel.appendByteArray(classOfDevice)
        parcel.append(leDeviceRole)
        parcel.appendByteArray(leTemporaryKey)
        parcel.appendByteArray(leAppearance)
        parcel.append(leFlags)
    }
}
