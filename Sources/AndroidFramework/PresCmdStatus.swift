import Binder

/// `com.android.ims.internal.uce.presence.PresCmdStatus`: how a request to
/// the presence service went.
///
/// Matches `PresCmdStatus.writeToParcel`, unchanged from Android 11 through
/// 16: two `int32`s, then the command and status with `writeParcelable`.
public struct PresCmdStatus: BinderParcelable, Hashable, Sendable {

    /// What the caller passed with the request.
    public var userData: Int32
    public var requestId: Int32
    public var cmdId: PresCmdId?
    public var status: StatusCode?

    public init(
        userData: Int32 = 0, requestId: Int32 = 0, cmdId: PresCmdId? = .unknown, status: StatusCode? = .success
    ) {
        self.userData = userData
        self.requestId = requestId
        self.cmdId = cmdId
        self.status = status
    }

    public init(from reader: inout Parcel.Reader) throws {
        userData = try reader.readInt32()
        requestId = try reader.readInt32()
        cmdId = try reader.readParcelable(PresCmdId.self)
        status = try reader.readParcelable(StatusCode.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(userData)
        parcel.append(requestId)
        try parcel.appendParcelable(cmdId)
        try parcel.appendParcelable(status)
    }
}
