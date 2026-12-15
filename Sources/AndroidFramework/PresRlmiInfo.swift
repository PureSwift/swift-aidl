import Binder

/// `com.android.ims.internal.uce.presence.PresRlmiInfo`: a presence list,
/// from its Resource List Meta-Information (RLMI) document.
///
/// Matches `PresRlmiInfo.writeToParcel`, unchanged from Android 11 through
/// 16: the fields in the order of the properties, with the flag as an `int32`
/// and the state with `writeParcelable`.
public struct PresRlmiInfo: BinderParcelable, Hashable, Sendable {

    public var uri: String?
    public var version: Int32

    /// Whether it has every contact, and not only changes.
    public var isFullState: Bool
    public var listName: String?
    public var requestId: Int32
    public var subscriptionState: PresSubscriptionState?

    /// Seconds.
    public var subscriptionExpireTime: Int32
    public var subscriptionTerminatedReason: String?

    public init(
        uri: String?, version: Int32 = 0, isFullState: Bool = false, listName: String? = "",
        requestId: Int32 = 0, subscriptionState: PresSubscriptionState? = nil,
        subscriptionExpireTime: Int32 = 0, subscriptionTerminatedReason: String? = nil
    ) {
        self.uri = uri
        self.version = version
        self.isFullState = isFullState
        self.listName = listName
        self.requestId = requestId
        self.subscriptionState = subscriptionState
        self.subscriptionExpireTime = subscriptionExpireTime
        self.subscriptionTerminatedReason = subscriptionTerminatedReason
    }

    public init(from reader: inout Parcel.Reader) throws {
        uri = try reader.readString()
        version = try reader.readInt32()
        isFullState = try reader.readInt32() != 0
        listName = try reader.readString()
        requestId = try reader.readInt32()
        subscriptionState = try reader.readParcelable(PresSubscriptionState.self)
        subscriptionExpireTime = try reader.readInt32()
        subscriptionTerminatedReason = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(uri)
        parcel.append(version)
        parcel.append(Int32(isFullState ? 1 : 0))
        parcel.appendOptionalString(listName)
        parcel.append(requestId)
        try parcel.appendParcelable(subscriptionState)
        parcel.append(subscriptionExpireTime)
        parcel.appendOptionalString(subscriptionTerminatedReason)
    }
}
