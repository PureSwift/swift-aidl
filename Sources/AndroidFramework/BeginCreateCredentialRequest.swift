import Binder

/// `android.service.credentials.BeginCreateCredentialRequest`: asks a
/// credential provider where it could save a new credential.
///
/// Matches `BeginCreateCredentialRequest.writeToParcel`, unchanged from
/// Android 14, which added it, through 16.
public struct BeginCreateCredentialRequest: BinderParcelable, Equatable, Sendable {

    /// The app that asks, or nil when the system does not say.
    public var callingAppInfo: CallingAppInfo?

    /// Such as `"android.credentials.TYPE_PASSWORD_CREDENTIAL"`. Java does
    /// not allow nil.
    public var type: String?

    /// What the app gave about the credential. Never the password itself.
    public var data: Bundle?

    public init(type: String?, data: Bundle? = Bundle(), callingAppInfo: CallingAppInfo? = nil) {
        self.callingAppInfo = callingAppInfo
        self.type = type
        self.data = data
    }

    public init(from reader: inout Parcel.Reader) throws {
        callingAppInfo = try reader.readPresent(CallingAppInfo.self)
        type = try reader.readString8()
        data = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(callingAppInfo)
        parcel.appendString8(type)
        try parcel.appendBundle(data)
    }
}
