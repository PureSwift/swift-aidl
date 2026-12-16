import Binder

/// `android.view.inputmethod.ExtractedTextRequest`: which of an editor's text
/// a keyboard wants.
///
/// Matches `ExtractedTextRequest.writeToParcel`, unchanged from Android 11
/// through 16.
public struct ExtractedTextRequest: BinderParcelable, Hashable, Sendable {

    /// Names the request in later updates.
    public var token: Int32

    /// `InputConnection.GET_TEXT_WITH_STYLES` (`1`), or 0.
    public var flags: Int32

    /// The most lines to send, as a hint.
    public var hintMaxLines: Int32

    /// The most characters to send, as a hint.
    public var hintMaxChars: Int32

    public init(token: Int32 = 0, flags: Int32 = 0, hintMaxLines: Int32 = 0, hintMaxChars: Int32 = 0) {
        self.token = token
        self.flags = flags
        self.hintMaxLines = hintMaxLines
        self.hintMaxChars = hintMaxChars
    }

    public init(from reader: inout Parcel.Reader) throws {
        token = try reader.readInt32()
        flags = try reader.readInt32()
        hintMaxLines = try reader.readInt32()
        hintMaxChars = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(token)
        parcel.append(flags)
        parcel.append(hintMaxLines)
        parcel.append(hintMaxChars)
    }
}
