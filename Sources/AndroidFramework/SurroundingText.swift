import Binder

/// `android.view.inputmethod.SurroundingText`: the text around the cursor of
/// an editor.
///
/// Matches `SurroundingText.writeToParcel`, unchanged from Android 12, which
/// added it, through 16: the text, the ends of the selection, and the offset.
public struct SurroundingText: BinderParcelable, Equatable, Sendable {

    public var text: CharSequence

    /// Where the selection starts and ends in ``text``. The same when there is
    /// only a cursor.
    public var selectionStart: Int32
    public var selectionEnd: Int32

    /// Where ``text`` starts in the editor's whole text, or `-1` if unknown.
    public var offset: Int32

    public init(_ text: CharSequence, selectionStart: Int32, selectionEnd: Int32, offset: Int32 = -1) {
        self.text = text
        self.selectionStart = selectionStart
        self.selectionEnd = selectionEnd
        self.offset = offset
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            try reader.readCharSequence() ?? "", selectionStart: try reader.readInt32(),
            selectionEnd: try reader.readInt32(), offset: try reader.readInt32()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendCharSequence(text)
        parcel.append(selectionStart)
        parcel.append(selectionEnd)
        parcel.append(offset)
    }
}
