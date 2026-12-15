import Binder

/// `com.android.ims.internal.uce.options.OptionsCmdStatus`: how a request to
/// the options service went.
///
/// Matches `OptionsCmdStatus.writeToParcel`, unchanged from Android 11
/// through 16: an `int32`, then the command, status and ``CapInfo`` with
/// `writeParcelable`.
public struct OptionsCmdStatus: BinderParcelable, Hashable, Sendable {

    /// What the caller passed with the request.
    public var userData: Int32
    public var cmdId: OptionsCmdId?
    public var status: StatusCode?
    public var capInfo: CapInfo?

    public init(
        userData: Int32 = 0, cmdId: OptionsCmdId? = .unknown, status: StatusCode? = .success,
        capInfo: CapInfo? = nil
    ) {
        self.userData = userData
        self.cmdId = cmdId
        self.status = status
        self.capInfo = capInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        userData = try reader.readInt32()
        cmdId = try reader.readParcelable(OptionsCmdId.self)
        status = try reader.readParcelable(StatusCode.self)
        capInfo = try reader.readParcelable(CapInfo.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(userData)
        try parcel.appendParcelable(cmdId)
        try parcel.appendParcelable(status)
        try parcel.appendParcelable(capInfo)
    }
}
