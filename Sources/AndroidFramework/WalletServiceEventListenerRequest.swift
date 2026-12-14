import Binder

/// `android.service.quickaccesswallet.WalletServiceEventListenerRequest`:
/// names a listener for a wallet service's events.
///
/// Matches `WalletServiceEventListenerRequest.writeToParcel`, unchanged from
/// Android 11 through 16: the listener id as a string.
public struct WalletServiceEventListenerRequest: BinderParcelable, Hashable, Sendable {

    public var listenerId: String?

    public init(listenerId: String?) {
        self.listenerId = listenerId
    }

    public init(from reader: inout Parcel.Reader) throws {
        listenerId = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(listenerId)
    }
}
