import Binder

/// `android.bluetooth.BluetoothActivityEnergyInfo`: how busy the Bluetooth
/// controller has been, and the energy it used.
///
/// Matches `BluetoothActivityEnergyInfo.writeToParcel`, unchanged from
/// Android 11 through 16: the timestamp as an `int64`, the stack state as an
/// `int32`, the times and energy as `int64`s, then each ``UidTraffic``, with
/// `writeTypedArray` up to Android 12 and `writeTypedList` after, which write
/// the same.
public struct BluetoothActivityEnergyInfo: BinderParcelable, Hashable, Sendable {

    /// Milliseconds of elapsed realtime since boot.
    public var timestampMillis: Int64

    /// `BT_STACK_STATE_*`, such as `BT_STACK_STATE_STATE_IDLE` (`3`).
    public var bluetoothStackState: Int32
    public var controllerTxTimeMillis: Int64
    public var controllerRxTimeMillis: Int64
    public var controllerIdleTimeMillis: Int64

    /// The product of current (mA), voltage (V) and time (ms).
    public var controllerEnergyUsed: Int64
    public var uidTraffic: [UidTraffic]?

    public init(
        timestampMillis: Int64, bluetoothStackState: Int32, controllerTxTimeMillis: Int64,
        controllerRxTimeMillis: Int64, controllerIdleTimeMillis: Int64, controllerEnergyUsed: Int64,
        uidTraffic: [UidTraffic]? = []
    ) {
        self.timestampMillis = timestampMillis
        self.bluetoothStackState = bluetoothStackState
        self.controllerTxTimeMillis = controllerTxTimeMillis
        self.controllerRxTimeMillis = controllerRxTimeMillis
        self.controllerIdleTimeMillis = controllerIdleTimeMillis
        self.controllerEnergyUsed = controllerEnergyUsed
        self.uidTraffic = uidTraffic
    }

    public init(from reader: inout Parcel.Reader) throws {
        timestampMillis = try reader.readInt64()
        bluetoothStackState = try reader.readInt32()
        controllerTxTimeMillis = try reader.readInt64()
        controllerRxTimeMillis = try reader.readInt64()
        controllerIdleTimeMillis = try reader.readInt64()
        controllerEnergyUsed = try reader.readInt64()
        uidTraffic = try reader.readTypedArray(UidTraffic.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(timestampMillis)
        parcel.append(bluetoothStackState)
        parcel.append(controllerTxTimeMillis)
        parcel.append(controllerRxTimeMillis)
        parcel.append(controllerIdleTimeMillis)
        parcel.append(controllerEnergyUsed)
        try parcel.appendTypedArray(uidTraffic)
    }
}
