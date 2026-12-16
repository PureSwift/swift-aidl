import Binder

/// `android.net.wifi.WifiConnectedSessionInfo`: a connection that an external
/// Wi-Fi scorer is to score.
///
/// Matches `WifiConnectedSessionInfo.writeToParcel`, unchanged from Android
/// 12, which added it, through 16.
public struct WifiConnectedSessionInfo: BinderParcelable, Hashable, Sendable {

    public var sessionId: Int32

    /// The user chose the network.
    public var isUserSelected: Bool

    public init(sessionId: Int32, isUserSelected: Bool) {
        self.sessionId = sessionId
        self.isUserSelected = isUserSelected
    }

    public init(from reader: inout Parcel.Reader) throws {
        sessionId = try reader.readInt32()
        isUserSelected = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(sessionId)
        parcel.append(isUserSelected)
    }
}
