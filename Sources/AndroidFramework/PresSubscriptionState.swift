import Binder

/// `com.android.ims.internal.uce.presence.PresSubscriptionState`: the state
/// of a subscription to contacts' presence.
///
/// Matches `PresSubscriptionState.writeToParcel`, unchanged from Android 11
/// through 16: the value as an `int32`. Values outside the named ones are
/// kept as they arrived.
public struct PresSubscriptionState: BinderParcelable, RawRepresentable, Hashable, Sendable {

    public var rawValue: Int32

    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.rawValue = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(rawValue)
    }
}

public extension PresSubscriptionState {

    /// `UCE_PRES_SUBSCRIPTION_STATE_ACTIVE`.
    static let active = PresSubscriptionState(rawValue: 0)
    /// `UCE_PRES_SUBSCRIPTION_STATE_PENDING`.
    static let pending = PresSubscriptionState(rawValue: 1)
    /// `UCE_PRES_SUBSCRIPTION_STATE_TERMINATED`.
    static let terminated = PresSubscriptionState(rawValue: 2)
    /// `UCE_PRES_SUBSCRIPTION_STATE_UNKNOWN`.
    static let unknown = PresSubscriptionState(rawValue: 3)
}
