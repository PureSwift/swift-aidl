import Binder

/// `com.android.ims.internal.uce.options.OptionsCapInfo`: what a contact can
/// do, from its reply to a SIP `OPTIONS` request.
///
/// Matches `OptionsCapInfo.writeToParcel`, unchanged from Android 11 through
/// 16: the SDP as a string, then the ``CapInfo`` with `writeParcelable`.
public struct OptionsCapInfo: BinderParcelable, Hashable, Sendable {

    /// The session description of the reply.
    public var sdp: String?
    public var capInfo: CapInfo?

    public init(sdp: String?, capInfo: CapInfo? = nil) {
        self.sdp = sdp
        self.capInfo = capInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        sdp = try reader.readString()
        capInfo = try reader.readParcelable(CapInfo.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(sdp)
        try parcel.appendParcelable(capInfo)
    }
}
