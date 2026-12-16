import Binder

/// `android.bluetooth.le.PeriodicAdvertisingReport`: data from a periodic
/// Bluetooth LE advertisement.
///
/// Matches `PeriodicAdvertisingReport.writeToParcel`, unchanged from Android
/// 11 through 16. The time it arrived, which Java has too, is not sent.
public struct PeriodicAdvertisingReport: BinderParcelable, Hashable, Sendable {

    public var syncHandle: Int32

    /// In dBm.
    public var txPower: Int32

    /// In dBm.
    public var rssi: Int32

    /// `DATA_*`: `0` complete, `2` truncated.
    public var dataStatus: Int32 = 0

    /// The raw data, as `ScanRecord.getBytes()` returns it.
    public var data: [UInt8]?

    public init(syncHandle: Int32, txPower: Int32, rssi: Int32, dataStatus: Int32 = 0, data: [UInt8]?) {
        self.syncHandle = syncHandle
        self.txPower = txPower
        self.rssi = rssi
        self.dataStatus = dataStatus
        self.data = data
    }

    public init(from reader: inout Parcel.Reader) throws {
        syncHandle = try reader.readInt32()
        txPower = try reader.readInt32()
        rssi = try reader.readInt32()
        dataStatus = try reader.readInt32()
        data = try reader.readInt32() == 1 ? try reader.readBytes() : nil
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(syncHandle)
        parcel.append(txPower)
        parcel.append(rssi)
        parcel.append(dataStatus)
        parcel.append(Int32(data == nil ? 0 : 1))
        if let data { parcel.append(bytes: data) }
    }
}
