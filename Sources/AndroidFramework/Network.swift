import Binder

/// `android.net.Network`: a network the device is connected to, by its
/// net id.
///
/// Matches `Network.writeToParcel`, unchanged from Android 11 through 16
/// (in the Connectivity module from Android 12): the net id as an `int32`.
public struct Network: BinderParcelable, Hashable, Sendable {

    /// The network's id in the system's netd.
    public var netId: Int32

    public init(netId: Int32) {
        self.netId = netId
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(netId: try reader.readInt32())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(netId)
    }
}
