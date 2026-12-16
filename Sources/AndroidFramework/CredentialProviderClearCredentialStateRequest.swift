import Binder

/// `android.service.credentials.ClearCredentialStateRequest`: tells a
/// credential provider to forget which credential the user picked in an app,
/// as after signing out.
///
/// The app's own request is ``ClearCredentialStateRequest``.
///
/// Matches `ClearCredentialStateRequest.writeToParcel`, unchanged from
/// Android 14, which added it, through 16.
public struct CredentialProviderClearCredentialStateRequest: BinderParcelable, Equatable, Sendable {

    /// The app that asks. Java does not allow nil.
    public var callingAppInfo: CallingAppInfo?

    /// What the app gave, as it is.
    public var data: Bundle

    public init(callingAppInfo: CallingAppInfo?, data: Bundle = Bundle()) {
        self.callingAppInfo = callingAppInfo
        self.data = data
    }

    public init(from reader: inout Parcel.Reader) throws {
        callingAppInfo = try reader.readPresent(CallingAppInfo.self)
        data = try reader.readRequiredBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(callingAppInfo)
        try parcel.appendBundle(data)
    }
}
