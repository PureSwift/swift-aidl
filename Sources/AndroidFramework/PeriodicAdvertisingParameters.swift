import Binder

/// `android.bluetooth.le.PeriodicAdvertisingParameters`: how to send
/// Bluetooth LE periodic advertising.
///
/// Matches `PeriodicAdvertisingParameters.writeToParcel`, unchanged from
/// Android 11 through 16: whether to include the power, then the interval, as
/// `int32`s.
public struct PeriodicAdvertisingParameters: BinderParcelable, Hashable, Sendable {

    public var includeTxPower: Bool

    /// In units of 1.25 ms, from `80` to `65_519`.
    public var interval: Int32

    public init(includeTxPower: Bool = false, interval: Int32 = 65_519) {
        self.includeTxPower = includeTxPower
        self.interval = interval
    }

    public init(from reader: inout Parcel.Reader) throws {
        includeTxPower = try reader.readInt32() != 0
        interval = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(includeTxPower ? 1 : 0))
        parcel.append(interval)
    }
}
