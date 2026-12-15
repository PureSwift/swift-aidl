import Binder

/// `android.os.connectivity.WifiActivityEnergyInfo`: how busy the Wi-Fi radio
/// has been.
///
/// Matches `WifiActivityEnergyInfo.writeToParcel`, unchanged from Android 11
/// through 16: the time since boot as an `int64`, the stack state as an
/// `int32`, then the four durations as `int64`s. The energy is not written:
/// Java works it out from the durations.
public struct WifiActivityEnergyInfo: BinderParcelable, Hashable, Sendable {

    public var timeSinceBootMillis: Int64

    /// `STACK_STATE_*`, such as `STACK_STATE_STATE_IDLE` (`3`).
    public var stackState: Int32
    public var controllerTxDurationMillis: Int64
    public var controllerRxDurationMillis: Int64
    public var controllerScanDurationMillis: Int64
    public var controllerIdleDurationMillis: Int64

    public init(
        timeSinceBootMillis: Int64, stackState: Int32, controllerTxDurationMillis: Int64,
        controllerRxDurationMillis: Int64, controllerScanDurationMillis: Int64,
        controllerIdleDurationMillis: Int64
    ) {
        self.timeSinceBootMillis = timeSinceBootMillis
        self.stackState = stackState
        self.controllerTxDurationMillis = controllerTxDurationMillis
        self.controllerRxDurationMillis = controllerRxDurationMillis
        self.controllerScanDurationMillis = controllerScanDurationMillis
        self.controllerIdleDurationMillis = controllerIdleDurationMillis
    }

    public init(from reader: inout Parcel.Reader) throws {
        timeSinceBootMillis = try reader.readInt64()
        stackState = try reader.readInt32()
        controllerTxDurationMillis = try reader.readInt64()
        controllerRxDurationMillis = try reader.readInt64()
        controllerScanDurationMillis = try reader.readInt64()
        controllerIdleDurationMillis = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(timeSinceBootMillis)
        parcel.append(stackState)
        parcel.append(controllerTxDurationMillis)
        parcel.append(controllerRxDurationMillis)
        parcel.append(controllerScanDurationMillis)
        parcel.append(controllerIdleDurationMillis)
    }
}
