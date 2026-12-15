import Binder

/// `android.app.contentsuggestions.ClassificationsRequest`: selections to
/// classify.
///
/// Matches `ClassificationsRequest.writeToParcel`, unchanged from Android 11
/// through 16: the selections with `writeTypedList`, then the extras as a
/// ``Bundle``.
public struct ClassificationsRequest: BinderParcelable, Equatable, Sendable {

    public var selections: [ContentSelection]?
    public var extras: Bundle?

    public init(selections: [ContentSelection]?, extras: Bundle? = nil) {
        self.selections = selections
        self.extras = extras
    }

    public init(from reader: inout Parcel.Reader) throws {
        selections = try reader.readTypedArray(ContentSelection.self)
        extras = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendTypedArray(selections)
        try parcel.appendBundle(extras)
    }
}
