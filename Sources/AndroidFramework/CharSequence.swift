import Binder

/// AIDL's built-in `CharSequence`: text, as `TextUtils.writeToParcel` writes
/// it.
///
/// Unstyled text is the kind `1` followed by the text as a UTF-8 `String8`.
/// Styled text (kind `0`) carries spans that cannot be skipped without
/// decoding every span type, so reading it fails; the text this type sends is
/// always unstyled.
public struct CharSequence: BinderParcelable, Hashable, Sendable, ExpressibleByStringLiteral, CustomStringConvertible {

    /// The text.
    public var string: String

    public init(_ string: String) {
        self.string = string
    }

    public init(stringLiteral value: String) {
        self.init(value)
    }

    public var description: String {
        string
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let string = try reader.readCharSequence() else { throw ParcelError.invalidLength(-1) }
        self.string = string
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendCharSequence(string)
    }
}
