import Binder

/// `android.bluetooth.UidTraffic`: how much an app has sent and received over
/// Bluetooth.
///
/// Matches `UidTraffic.writeToParcel`, unchanged from Android 11 through 16:
/// the uid as an `int32`, then the bytes received and sent as `int64`s.
public struct UidTraffic: BinderParcelable, Hashable, Sendable {

    public var appUid: Int32
    public var rxBytes: Int64
    public var txBytes: Int64

    public init(appUid: Int32, rxBytes: Int64, txBytes: Int64) {
        self.appUid = appUid
        self.rxBytes = rxBytes
        self.txBytes = txBytes
    }

    public init(from reader: inout Parcel.Reader) throws {
        appUid = try reader.readInt32()
        rxBytes = try reader.readInt64()
        txBytes = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(appUid)
        parcel.append(rxBytes)
        parcel.append(txBytes)
    }
}
