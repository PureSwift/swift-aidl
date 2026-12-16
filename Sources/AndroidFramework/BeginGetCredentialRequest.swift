import Binder

/// `android.service.credentials.BeginGetCredentialRequest`: asks a credential
/// provider what it can offer an app.
///
/// Matches `BeginGetCredentialRequest.writeToParcel`, unchanged from Android
/// 14, which added it, through 16.
public struct BeginGetCredentialRequest: BinderParcelable, Equatable, Sendable {

    /// The app that asks, or nil when the system does not say.
    public var callingAppInfo: CallingAppInfo?
    public var options: [BeginGetCredentialOption]

    public init(options: [BeginGetCredentialOption], callingAppInfo: CallingAppInfo? = nil) {
        self.callingAppInfo = callingAppInfo
        self.options = options
    }

    public init(from reader: inout Parcel.Reader) throws {
        callingAppInfo = try reader.readPresent(CallingAppInfo.self)
        options = try reader.readTypedArray(BeginGetCredentialOption.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(callingAppInfo)
        try parcel.appendTypedArray(options)
    }
}
