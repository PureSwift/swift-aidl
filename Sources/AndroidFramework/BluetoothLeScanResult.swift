import Binder

/// `android.bluetooth.le.ScanResult`: an advertisement found by a Bluetooth
/// LE scan.
///
/// Named `BluetoothLeScanResult` here, since Wi-Fi's ``WifiScanResult`` has
/// the same Java simple name. Matches `ScanResult.writeToParcel`, the same on
/// Android 11 through 16: the device and the scan record each behind a `1` or
/// `0` marker, the record as a byte array, then the RSSI, the timestamp, the
/// event type, the primary and secondary PHYs, the advertising set ID, the
/// transmit power and the periodic advertising interval.
public struct BluetoothLeScanResult: BinderParcelable, Hashable, Sendable {

    public var device: BluetoothDevice?

    /// The raw advertisement and scan response, as `ScanRecord.getBytes()`
    /// returns them.
    public var scanRecord: [UInt8]?

    /// In dBm.
    public var rssi: Int32

    /// When the advertisement was seen, in nanoseconds since boot.
    public var timestampNanos: Int64

    /// Bits of the advertising event type: `1` connectable, `2` scannable,
    /// `16` legacy, and so on.
    public var eventType: Int32

    /// `BluetoothDevice.PHY_LE_*`.
    public var primaryPhy: Int32

    /// `BluetoothDevice.PHY_LE_*`, or `0` for none.
    public var secondaryPhy: Int32

    /// `255` for none.
    public var advertisingSid: Int32

    /// In dBm, `127` when not present.
    public var txPower: Int32

    /// In units of 1.25 ms, `0` for none.
    public var periodicAdvertisingInterval: Int32

    public init(
        device: BluetoothDevice?, scanRecord: [UInt8]?, rssi: Int32, timestampNanos: Int64,
        eventType: Int32 = 0x11, primaryPhy: Int32 = 1, secondaryPhy: Int32 = 0, advertisingSid: Int32 = 255,
        txPower: Int32 = 127, periodicAdvertisingInterval: Int32 = 0
    ) {
        self.device = device
        self.scanRecord = scanRecord
        self.rssi = rssi
        self.timestampNanos = timestampNanos
        self.eventType = eventType
        self.primaryPhy = primaryPhy
        self.secondaryPhy = secondaryPhy
        self.advertisingSid = advertisingSid
        self.txPower = txPower
        self.periodicAdvertisingInterval = periodicAdvertisingInterval
    }

    public init(from reader: inout Parcel.Reader) throws {
        let device = try reader.readInt32() == 1 ? try BluetoothDevice(from: &reader) : nil
        let scanRecord = try reader.readInt32() == 1 ? try reader.readBytes() : nil
        self.init(
            device: device, scanRecord: scanRecord, rssi: try reader.readInt32(),
            timestampNanos: try reader.readInt64(), eventType: try reader.readInt32(),
            primaryPhy: try reader.readInt32(), secondaryPhy: try reader.readInt32(),
            advertisingSid: try reader.readInt32(), txPower: try reader.readInt32(),
            periodicAdvertisingInterval: try reader.readInt32()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        if let device {
            parcel.append(Int32(1))
            try device.write(to: &parcel)
        } else {
            parcel.append(Int32(0))
        }
        if let scanRecord {
            parcel.append(Int32(1))
            parcel.append(bytes: scanRecord)
        } else {
            parcel.append(Int32(0))
        }
        parcel.append(rssi)
        parcel.append(timestampNanos)
        parcel.append(eventType)
        parcel.append(primaryPhy)
        parcel.append(secondaryPhy)
        parcel.append(advertisingSid)
        parcel.append(txPower)
        parcel.append(periodicAdvertisingInterval)
    }
}
