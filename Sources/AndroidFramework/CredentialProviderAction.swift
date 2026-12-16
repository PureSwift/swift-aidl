import Binder

/// `android.service.credentials.Action`: something else the user can do in
/// the provider's app, such as managing credentials or unlocking them.
///
/// Matches `Action.writeToParcel`, unchanged from Android 14, which added it,
/// through 16.
public struct CredentialProviderAction: BinderParcelable, Equatable, Sendable {

    /// What to show, and the intent to send once picked, as the
    /// `androidx.credentials` library makes it. Java does not allow nil.
    public var slice: Slice?

    public init(slice: Slice?) {
        self.slice = slice
    }

    public init(from reader: inout Parcel.Reader) throws {
        slice = try reader.readPresent(Slice.self)
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(slice)
    }
}
