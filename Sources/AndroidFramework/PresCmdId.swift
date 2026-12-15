import Binder

/// `com.android.ims.internal.uce.presence.PresCmdId`: which request to the
/// presence service a result is for.
///
/// Matches `PresCmdId.writeToParcel`, unchanged from Android 11 through 16:
/// the value as an `int32`. Values outside the named ones are kept as they
/// arrived.
public struct PresCmdId: BinderParcelable, RawRepresentable, Hashable, Sendable {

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

public extension PresCmdId {

    /// `UCE_PRES_CMD_GET_VERSION`.
    static let getVersion = PresCmdId(rawValue: 0)
    /// `UCE_PRES_CMD_PUBLISHMYCAP`.
    static let publishMyCapabilities = PresCmdId(rawValue: 1)
    /// `UCE_PRES_CMD_GETCONTACTCAP`.
    static let getContactCapabilities = PresCmdId(rawValue: 2)
    /// `UCE_PRES_CMD_GETCONTACTLISTCAP`.
    static let getContactListCapabilities = PresCmdId(rawValue: 3)
    /// `UCE_PRES_CMD_SETNEWFEATURETAG`.
    static let setNewFeatureTag = PresCmdId(rawValue: 4)
    /// `UCE_PRES_CMD_REENABLE_SERVICE`.
    static let reenableService = PresCmdId(rawValue: 5)
    /// `UCE_PRES_CMD_UNKNOWN`.
    static let unknown = PresCmdId(rawValue: 6)
}
