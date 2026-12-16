import Binder

/// `android.net.wifi.BlockingOption`: how long not to connect to a network
/// after disconnecting from it.
///
/// Matches `BlockingOption.writeToParcel` in Android 16, which added it.
public struct BlockingOption: BinderParcelable, Hashable, Sendable {

    public var disableTimeSeconds: Int32

    /// Block only the access point in use, not the whole network.
    public var isBssidOnly = false

    public init(disableTimeSeconds: Int32, isBssidOnly: Bool = false) {
        self.disableTimeSeconds = disableTimeSeconds
        self.isBssidOnly = isBssidOnly
    }

    public init(from reader: inout Parcel.Reader) throws {
        disableTimeSeconds = try reader.readInt32()
        isBssidOnly = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(disableTimeSeconds)
        parcel.append(isBssidOnly)
    }
}
