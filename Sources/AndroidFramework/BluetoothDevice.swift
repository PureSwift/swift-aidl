import Binder

/// `android.bluetooth.BluetoothDevice`: a remote Bluetooth device, by address.
///
/// Matches `BluetoothDevice.writeToParcel` for ``AndroidRelease/current``: the
/// address as a `String16`, then, from Android 14, the address type as an
/// `int32`. Java rejects a null address when it reads one, so this does too.
public struct BluetoothDevice: BinderParcelable, Hashable, Sendable {

    /// The hardware address, such as `"00:11:22:AA:BB:CC"`.
    public var address: String

    /// Whether the address is public, random, or not known. Before Android 14
    /// it is not written, and reads as public.
    public var addressType: AddressType

    public init(address: String, addressType: AddressType = .public) {
        self.address = address
        self.addressType = addressType
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let address = try reader.readString() else {
            throw ParcelError.invalidLength(-1)
        }
        self.address = address
        addressType = AndroidRelease.current >= .android14 ? AddressType(rawValue: try reader.readInt32()) : .public
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(address)
        if AndroidRelease.current >= .android14 { parcel.append(addressType.rawValue) }
    }
}

public extension BluetoothDevice {

    /// `BluetoothDevice.ADDRESS_TYPE_*`. Values outside the named ones are kept
    /// as they arrived.
    struct AddressType: RawRepresentable, Hashable, Sendable {
        public var rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        public static let `public` = AddressType(rawValue: 0)
        public static let random = AddressType(rawValue: 1)
        public static let anonymous = AddressType(rawValue: 0xFF)
        public static let unknown = AddressType(rawValue: 0xFFFF)
    }
}
