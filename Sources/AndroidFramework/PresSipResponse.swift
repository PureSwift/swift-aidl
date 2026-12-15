import Binder

/// `com.android.ims.internal.uce.presence.PresSipResponse`: the network's SIP
/// response to a presence request.
///
/// Matches `PresSipResponse.writeToParcel` for ``AndroidRelease/current``:
/// the request id and response code as `int32`s, the reason as a string, the
/// command with `writeParcelable`, the delay as an `int32`, then, from
/// Android 12, the reason header as a string.
public struct PresSipResponse: BinderParcelable, Hashable, Sendable {

    public var requestId: Int32

    /// Such as `200`.
    public var sipResponseCode: Int32

    /// Such as `"OK"`.
    public var reasonPhrase: String?
    public var cmdId: PresCmdId?

    /// Seconds to wait before trying again.
    public var retryAfter: Int32

    /// Not written before Android 12.
    public var reasonHeader: String?

    public init(
        requestId: Int32 = 0, sipResponseCode: Int32 = 0, reasonPhrase: String? = "",
        cmdId: PresCmdId? = .unknown, retryAfter: Int32 = 0, reasonHeader: String? = ""
    ) {
        self.requestId = requestId
        self.sipResponseCode = sipResponseCode
        self.reasonPhrase = reasonPhrase
        self.cmdId = cmdId
        self.retryAfter = retryAfter
        self.reasonHeader = reasonHeader
    }

    public init(from reader: inout Parcel.Reader) throws {
        requestId = try reader.readInt32()
        sipResponseCode = try reader.readInt32()
        reasonPhrase = try reader.readString()
        cmdId = try reader.readParcelable(PresCmdId.self)
        retryAfter = try reader.readInt32()
        reasonHeader = AndroidRelease.current >= .android12 ? try reader.readString() : ""
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(requestId)
        parcel.append(sipResponseCode)
        parcel.appendOptionalString(reasonPhrase)
        try parcel.appendParcelable(cmdId)
        parcel.append(retryAfter)
        if AndroidRelease.current >= .android12 { parcel.appendOptionalString(reasonHeader) }
    }
}
