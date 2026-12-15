import Binder

/// `android.app.contentsuggestions.ContentSelection`: something on screen
/// that a content suggestions service selected.
///
/// Matches `ContentSelection.writeToParcel`, unchanged from Android 11
/// through 16: the id as a string, then the extras as a ``Bundle``.
public struct ContentSelection: BinderParcelable, Equatable, Sendable {

    public var id: String?
    public var extras: Bundle?

    public init(id: String?, extras: Bundle? = nil) {
        self.id = id
        self.extras = extras
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readString()
        extras = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(id)
        try parcel.appendBundle(extras)
    }
}
