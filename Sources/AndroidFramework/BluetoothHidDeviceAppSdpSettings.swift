import Binder

/// `android.bluetooth.BluetoothHidDeviceAppSdpSettings`: how an app that acts
/// as a Bluetooth keyboard, mouse or the like describes itself.
///
/// Matches `BluetoothHidDeviceAppSdpSettings.writeToParcel`, unchanged from
/// Android 11 through 16.
public struct BluetoothHidDeviceAppSdpSettings: BinderParcelable, Hashable, Sendable {

    public var name: String?
    public var description: String?
    public var provider: String?

    /// `BluetoothHidDevice.SUBCLASS*`.
    public var subclass: UInt8

    /// The HID report descriptor, of up to 2,048 bytes.
    public var descriptors: [UInt8]?

    public init(name: String?, subclass: UInt8, descriptors: [UInt8]?) {
        self.name = name
        self.subclass = subclass
        self.descriptors = descriptors
    }

    public init(from reader: inout Parcel.Reader) throws {
        name = try reader.readString()
        description = try reader.readString()
        provider = try reader.readString()
        subclass = UInt8(truncatingIfNeeded: try reader.readInt32())
        descriptors = try reader.readBytes()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(name)
        parcel.appendOptionalString(description)
        parcel.appendOptionalString(provider)
        parcel.append(Int32(Int8(bitPattern: subclass)))
        parcel.appendByteArray(descriptors)
    }
}
