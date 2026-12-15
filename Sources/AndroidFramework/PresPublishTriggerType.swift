import Binder

/// `com.android.ims.internal.uce.presence.PresPublishTriggerType`: why a
/// device should publish its capabilities again.
///
/// Matches `PresPublishTriggerType.writeToParcel`, unchanged from Android 11
/// through 16: the value as an `int32`. Values outside the named ones are
/// kept as they arrived.
public struct PresPublishTriggerType: BinderParcelable, RawRepresentable, Hashable, Sendable {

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

public extension PresPublishTriggerType {

    /// `UCE_PRES_PUBLISH_TRIGGER_ETAG_EXPIRED`.
    static let etagExpired = PresPublishTriggerType(rawValue: 0)
    /// `UCE_PRES_PUBLISH_TRIGGER_MOVE_TO_LTE_VOPS_DISABLED`.
    static let moveToLTEVoPSDisabled = PresPublishTriggerType(rawValue: 1)
    /// `UCE_PRES_PUBLISH_TRIGGER_MOVE_TO_LTE_VOPS_ENABLED`.
    static let moveToLTEVoPSEnabled = PresPublishTriggerType(rawValue: 2)
    /// `UCE_PRES_PUBLISH_TRIGGER_MOVE_TO_EHRPD`.
    static let moveToEHRPD = PresPublishTriggerType(rawValue: 3)
    /// `UCE_PRES_PUBLISH_TRIGGER_MOVE_TO_HSPAPLUS`.
    static let moveToHSPAPlus = PresPublishTriggerType(rawValue: 4)
    /// `UCE_PRES_PUBLISH_TRIGGER_MOVE_TO_3G`.
    static let moveTo3G = PresPublishTriggerType(rawValue: 5)
    /// `UCE_PRES_PUBLISH_TRIGGER_MOVE_TO_2G`.
    static let moveTo2G = PresPublishTriggerType(rawValue: 6)
    /// `UCE_PRES_PUBLISH_TRIGGER_MOVE_TO_WLAN`.
    static let moveToWLAN = PresPublishTriggerType(rawValue: 7)
    /// `UCE_PRES_PUBLISH_TRIGGER_MOVE_TO_IWLAN`.
    static let moveToIWLAN = PresPublishTriggerType(rawValue: 8)
    /// `UCE_PRES_PUBLISH_TRIGGER_UNKNOWN`.
    static let unknown = PresPublishTriggerType(rawValue: 9)
    /// `UCE_PRES_PUBLISH_TRIGGER_MOVE_TO_NR5G_VOPS_DISABLED`.
    static let moveToNR5GVoPSDisabled = PresPublishTriggerType(rawValue: 10)
    /// `UCE_PRES_PUBLISH_TRIGGER_MOVE_TO_NR5G_VOPS_ENABLED`.
    static let moveToNR5GVoPSEnabled = PresPublishTriggerType(rawValue: 11)
}
