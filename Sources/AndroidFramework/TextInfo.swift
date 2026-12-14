import Binder

/// `android.view.textservice.TextInfo`: text to spell check.
///
/// Matches `TextInfo.writeToParcel`, unchanged from Android 11 through 16:
/// the text as a `CharSequence` (plain text only), then the cookie and
/// sequence number as `int32`s.
public struct TextInfo: BinderParcelable, Hashable, Sendable {

    public var text: String?
    public var cookie: Int32
    public var sequenceNumber: Int32

    public init(text: String?, cookie: Int32 = 0, sequenceNumber: Int32 = 0) {
        self.text = text
        self.cookie = cookie
        self.sequenceNumber = sequenceNumber
    }

    public init(from reader: inout Parcel.Reader) throws {
        text = try reader.readCharSequence()
        cookie = try reader.readInt32()
        sequenceNumber = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendCharSequence(text)
        parcel.append(cookie)
        parcel.append(sequenceNumber)
    }
}
