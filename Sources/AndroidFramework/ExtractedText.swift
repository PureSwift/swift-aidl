import Binder

/// `android.view.inputmethod.ExtractedText`: an editor's text, or the part of
/// it that changed, as a full-screen keyboard shows it.
///
/// Matches `ExtractedText.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct ExtractedText: BinderParcelable, Hashable, Sendable {

    /// `FLAG_SINGLE_LINE`: the text has one line.
    public static let singleLineFlag: Int32 = 0x1

    /// `FLAG_SELECTING`: the user is selecting text.
    public static let selectingFlag: Int32 = 0x2

    public var text: CharSequence?

    /// Where ``text`` starts in the editor, in UTF-16 code units, as are the
    /// offsets that follow.
    public var startOffset: Int32

    /// Where the changed part starts, or `-1` when ``text`` is all of it.
    public var partialStartOffset: Int32

    /// Where the changed part ended, before the change.
    public var partialEndOffset: Int32

    /// In ``text``, as is the end.
    public var selectionStart: Int32
    public var selectionEnd: Int32

    /// ``singleLineFlag`` and ``selectingFlag``.
    public var flags: Int32

    /// Shown when there is no text.
    public var hint: CharSequence?

    public init(
        text: CharSequence?, startOffset: Int32 = 0, partialStartOffset: Int32 = -1,
        partialEndOffset: Int32 = 0, selectionStart: Int32 = 0, selectionEnd: Int32 = 0, flags: Int32 = 0,
        hint: CharSequence? = nil
    ) {
        self.text = text
        self.startOffset = startOffset
        self.partialStartOffset = partialStartOffset
        self.partialEndOffset = partialEndOffset
        self.selectionStart = selectionStart
        self.selectionEnd = selectionEnd
        self.flags = flags
        self.hint = hint
    }

    public init(from reader: inout Parcel.Reader) throws {
        text = try reader.readCharSequence()
        startOffset = try reader.readInt32()
        partialStartOffset = try reader.readInt32()
        partialEndOffset = try reader.readInt32()
        selectionStart = try reader.readInt32()
        selectionEnd = try reader.readInt32()
        flags = try reader.readInt32()
        hint = try reader.readCharSequence()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendCharSequence(text)
        parcel.append(startOffset)
        parcel.append(partialStartOffset)
        parcel.append(partialEndOffset)
        parcel.append(selectionStart)
        parcel.append(selectionEnd)
        parcel.append(flags)
        try parcel.appendCharSequence(hint)
    }
}
