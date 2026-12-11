import Binder

/// `android.companion.AssociatedDevice`: the device a companion app was
/// associated with. Android 14 added it.
///
/// Matches `AssociatedDevice.writeToParcel`, unchanged from Android 14 through
/// 16: the device type, then the device in place.
public enum AssociatedDevice: BinderParcelable, Hashable, Sendable {

    /// A classic Bluetooth device, type `0`.
    case bluetooth(BluetoothDevice)

    /// A Bluetooth LE scan result, type `1`.
    case bluetoothLe(BluetoothLeScanResult)

    /// A Wi-Fi scan result, type `2`.
    case wifi(WifiScanResult)

    public init(from reader: inout Parcel.Reader) throws {
        let type = try reader.readInt32()
        switch type {
        case 0: self = .bluetooth(try BluetoothDevice(from: &reader))
        case 1: self = .bluetoothLe(try BluetoothLeScanResult(from: &reader))
        case 2: self = .wifi(try WifiScanResult(from: &reader))
        default: throw AssociatedDeviceError.unknownType(type)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        switch self {
        case let .bluetooth(device):
            parcel.append(Int32(0))
            try device.write(to: &parcel)
        case let .bluetoothLe(result):
            parcel.append(Int32(1))
            try result.write(to: &parcel)
        case let .wifi(result):
            parcel.append(Int32(2))
            try result.write(to: &parcel)
        }
    }
}

/// Errors reading an ``AssociatedDevice``.
public enum AssociatedDeviceError: Error, Equatable, Sendable {

    /// The device type is not one Java knows, so its fields cannot be read.
    case unknownType(Int32)
}
