import Binder

/// `android.service.credentials.RemoteEntry`: lets the user pick a credential
/// on another device, or save one there.
///
/// Matches `RemoteEntry.writeToParcel`, unchanged from Android 14, which
/// added it, through 16.
public struct RemoteEntry: BinderParcelable, Equatable, Sendable {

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
