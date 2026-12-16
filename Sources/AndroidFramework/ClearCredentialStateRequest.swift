import Binder

/// `android.credentials.ClearCredentialStateRequest`: tells the credential
/// providers to forget which credential the user picked, as after signing
/// out.
///
/// Matches `ClearCredentialStateRequest.writeToParcel`, unchanged from
/// Android 14, which added it, through 16.
public struct ClearCredentialStateRequest: BinderParcelable, Equatable, Sendable {

    /// Passed to the providers as it is.
    public var data: Bundle = Bundle()

    public init(data: Bundle = Bundle()) {
        self.data = data
    }

    public init(from reader: inout Parcel.Reader) throws {
        data = try reader.readRequiredBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendBundle(data)
    }
}
