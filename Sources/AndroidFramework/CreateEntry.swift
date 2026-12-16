import Binder

/// `android.service.credentials.CreateEntry`: a place the provider can save a
/// new credential, such as one of the user's accounts.
///
/// Matches `CreateEntry.writeToParcel`, unchanged from Android 14, which
/// added it, through 16.
public struct CreateEntry: BinderParcelable, Equatable, Sendable {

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
