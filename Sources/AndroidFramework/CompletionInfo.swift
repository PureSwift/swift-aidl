import Binder

/// `android.view.inputmethod.CompletionInfo`: a completion an editor offers
/// the input method.
///
/// Matches `CompletionInfo.writeToParcel`, unchanged from Android 11 through
/// 16: the id as an `int64`, the position as an `int32`, then the text and
/// label as `CharSequence`s.
public struct CompletionInfo: BinderParcelable, Hashable, Sendable {

    public var id: Int64
    public var position: Int32
    public var text: CharSequence?
    public var label: CharSequence?

    public init(id: Int64, position: Int32, text: CharSequence?, label: CharSequence? = nil) {
        self.id = id
        self.position = position
        self.text = text
        self.label = label
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readInt64()
        position = try reader.readInt32()
        text = try reader.readCharSequence()
        label = try reader.readCharSequence()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        parcel.append(position)
        try parcel.appendCharSequence(text)
        try parcel.appendCharSequence(label)
    }
}
