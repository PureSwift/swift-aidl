import Binder

/// `com.android.ims.internal.uce.options.OptionsCmdId`: which request to the
/// options service a result is for.
///
/// Matches `OptionsCmdId.writeToParcel`, unchanged from Android 11 through
/// 16: the value as an `int32`. Values outside the named ones are kept as
/// they arrived.
public struct OptionsCmdId: BinderParcelable, RawRepresentable, Hashable, Sendable {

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

public extension OptionsCmdId {

    /// `UCE_OPTIONS_CMD_GETMYCDINFO`.
    static let getMyInfo = OptionsCmdId(rawValue: 0)
    /// `UCE_OPTIONS_CMD_SETMYCDINFO`.
    static let setMyInfo = OptionsCmdId(rawValue: 1)
    /// `UCE_OPTIONS_CMD_GETCONTACTCAP`.
    static let getContactCapabilities = OptionsCmdId(rawValue: 2)
    /// `UCE_OPTIONS_CMD_GETCONTACTLISTCAP`.
    static let getContactListCapabilities = OptionsCmdId(rawValue: 3)
    /// `UCE_OPTIONS_CMD_RESPONSEINCOMINGOPTIONS`.
    static let respondToIncomingOptions = OptionsCmdId(rawValue: 4)
    /// `UCE_OPTIONS_CMD_GET_VERSION`.
    static let getVersion = OptionsCmdId(rawValue: 5)
    /// `UCE_OPTIONS_CMD_UNKNOWN`.
    static let unknown = OptionsCmdId(rawValue: 6)
}
