import Binder

/// `android.content.pm.InstantAppRequestInfo`: what the system asks an
/// instant app resolver about.
///
/// Matches `InstantAppRequestInfo.writeToParcel`, unchanged from Android 11
/// through 16: an `int32` of flags, the intent with `writeTypedObject`, the
/// digest prefix with `writeIntArray` if there is one, the user with
/// `writeTypedObject`, then the token as a string.
public struct InstantAppRequestInfo: BinderParcelable, Equatable, Sendable {

    public var intent: Intent?

    /// The start of the SHA-256 digests of the host and its parent domains.
    public var hostDigestPrefix: [Int32]?
    public var userHandle: UserHandle?

    /// Whether an instant app made the request.
    public var isRequesterInstantApp: Bool

    /// Ties the request to what is logged about it.
    public var token: String?

    public init(
        intent: Intent?, hostDigestPrefix: [Int32]? = nil, userHandle: UserHandle?,
        isRequesterInstantApp: Bool = false, token: String?
    ) {
        self.intent = intent
        self.hostDigestPrefix = hostDigestPrefix
        self.userHandle = userHandle
        self.isRequesterInstantApp = isRequesterInstantApp
        self.token = token
    }

    /// The bit that says the digest prefix follows.
    private static let hasHostDigestPrefix: Int32 = 0x2

    /// The bit that says an instant app made the request.
    private static let requesterInstantApp: Int32 = 0x8

    public init(from reader: inout Parcel.Reader) throws {
        let fields = try reader.readInt32()
        isRequesterInstantApp = fields & Self.requesterInstantApp != 0
        intent = try reader.readPresent(Intent.self)
        hostDigestPrefix = fields & Self.hasHostDigestPrefix != 0 ? try reader.readInt32Array() : nil
        userHandle = try reader.readPresent(UserHandle.self)
        token = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        var fields: Int32 = 0
        if isRequesterInstantApp { fields |= Self.requesterInstantApp }
        if hostDigestPrefix != nil { fields |= Self.hasHostDigestPrefix }
        parcel.append(fields)
        try parcel.appendPresent(intent)
        if let hostDigestPrefix { parcel.appendInt32Array(hostDigestPrefix) }
        try parcel.appendPresent(userHandle)
        parcel.appendOptionalString(token)
    }
}
