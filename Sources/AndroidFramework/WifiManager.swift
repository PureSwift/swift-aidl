import Binder

/// A namespace for types nested in `android.net.wifi.WifiManager`.
public enum WifiManager {}

extension WifiManager {

    /// `WifiManager.AddNetworkResult`: what came of adding a network.
    ///
    /// Matches `AddNetworkResult.writeToParcel`, unchanged from Android 12, which
    /// added it, through 16.
    public struct AddNetworkResult: BinderParcelable, Hashable, Sendable {

        /// `STATUS_*`, `0` for success.
        public var statusCode: Int32

        /// The network, or `-1` on failure.
        public var networkId: Int32

        public init(statusCode: Int32, networkId: Int32) {
            self.statusCode = statusCode
            self.networkId = networkId
        }

        public init(from reader: inout Parcel.Reader) throws {
            statusCode = try reader.readInt32()
            networkId = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(statusCode)
            parcel.append(networkId)
        }
    }
}
