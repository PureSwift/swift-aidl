import Binder

/// `android.view.inputmethod.CorrectionInfo`: a correction that the keyboard
/// made, for the editor to show.
///
/// Matches `CorrectionInfo.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct CorrectionInfo: BinderParcelable, Hashable, Sendable {

    /// Where the text starts, in UTF-16 code units.
    public var offset: Int32

    /// What was replaced.
    public var oldText: CharSequence?

    /// What replaced it.
    public var newText: CharSequence?

    public init(offset: Int32, oldText: CharSequence?, newText: CharSequence?) {
        self.offset = offset
        self.oldText = oldText
        self.newText = newText
    }

    public init(from reader: inout Parcel.Reader) throws {
        offset = try reader.readInt32()
        oldText = try reader.readCharSequence()
        newText = try reader.readCharSequence()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(offset)
        try parcel.appendCharSequence(oldText)
        try parcel.appendCharSequence(newText)
    }
}
