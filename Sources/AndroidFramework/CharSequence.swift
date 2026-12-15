import Binder

/// AIDL's built-in `CharSequence`: text that can be styled, as
/// `TextUtils.writeToParcel` writes it.
///
/// Unstyled text is the kind `1`, then the text as a UTF-8 `String8`. Styled
/// text is the kind `0`, the text, then for each span its type, its own
/// fields, and where it starts and ends and its flags, all as `int32`s. A `0`
/// ends the spans.
///
/// It can be written as a string literal when it has no styles.
public struct CharSequence: BinderParcelable, Sendable, ExpressibleByStringLiteral, CustomStringConvertible {

    /// The text.
    public var string: String

    /// The styles of parts of the text. Text without any is sent unstyled.
    public var spans: [Span]

    public init(_ string: String, spans: [Span] = []) {
        self.string = string
        self.spans = spans
    }

    public init(stringLiteral value: String) {
        self.init(value)
    }

    public var description: String {
        string
    }

    /// Style part of the text, or all of it.
    ///
    /// - Parameters:
    ///   - style: How to style it.
    ///   - range: Which part, as indices into ``string``.
    ///   - flags: `Spanned.SPAN_*`, which matter when the text is edited.
    public mutating func addSpan(
        _ style: Span.Style, in range: Range<String.Index>? = nil, flags: Int32 = Span.exclusiveExclusive
    ) {
        let range = range ?? string.startIndex ..< string.endIndex
        spans.append(Span(
            style, start: Int32(range.lowerBound.utf16Offset(in: string)),
            end: Int32(range.upperBound.utf16Offset(in: string)), flags: flags
        ))
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let text = try reader.readCharSequence() else { throw ParcelError.invalidLength(-1) }
        self = text
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendCharSequence(self)
    }
}

extension CharSequence: Hashable {

    /// Equal when the text and its styles are.
    public static func == (lhs: CharSequence, rhs: CharSequence) -> Bool {
        lhs.string == rhs.string && lhs.spans == rhs.spans
    }

    /// By the text alone, since spans can hold values that cannot be hashed.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(string)
    }
}

// MARK: - Spans

public extension CharSequence {

    /// A style for part of some text.
    struct Span: Equatable, Sendable {

        /// `SPAN_EXCLUSIVE_EXCLUSIVE`: text inserted at either end of the span
        /// is not styled.
        public static let exclusiveExclusive: Int32 = 0x21

        /// How the text is styled.
        public var style: Style

        /// Where the span starts and ends, in UTF-16 code units. Java throws
        /// when it reads a span that does not fit its text.
        public var start: Int32
        public var end: Int32

        /// `Spanned.SPAN_*`, which matter when the text is edited.
        public var flags: Int32

        public init(_ style: Style, start: Int32, end: Int32, flags: Int32 = exclusiveExclusive) {
            self.style = style
            self.start = start
            self.end = end
            self.flags = flags
        }
    }

    /// Text has a span of a type that ``AndroidRelease/current`` does not
    /// have. Its size is unknown, so nothing after it can be read.
    struct UnknownSpanError: Error, Equatable, Sendable {

        /// The type, one of `TextUtils`' `*_SPAN`.
        public var type: Int32

        public init(type: Int32) {
            self.type = type
        }
    }
}

// MARK: - Parcel

extension CharSequence {

    /// Those that ``AndroidRelease/current`` has. Java cannot read past others,
    /// so they are not sent.
    fileprivate var writtenSpans: [Span] {
        let release = AndroidRelease.current
        return spans.filter { $0.style.firstRelease <= release }
    }

    /// How many bytes `appendCharSequence` writes, for a ``Bundle`` to give its
    /// length.
    static func encodedSize(of text: CharSequence?) throws -> Int {
        var string = Parcel()
        string.appendString8(text?.string)
        let spans = text?.writtenSpans ?? []
        guard !spans.isEmpty else { return 4 + string.count }
        // Each has a type, start, end and flags, and a zero ends them.
        return try spans.reduce(4 + string.count + 4) { $0 + 16 + (try $1.style.encodedSize()) }
    }
}

extension Parcel {

    /// `TextUtils.writeToParcel`.
    mutating func appendCharSequence(_ text: CharSequence?) throws {
        let spans = text?.writtenSpans ?? []
        append(Int32(spans.isEmpty ? 1 : 0))
        appendString8(text?.string)
        guard !spans.isEmpty else { return }
        for span in spans {
            append(span.style.type)
            try span.style.write(to: &self)
            append(span.start)
            append(span.end)
            append(span.flags)
        }
        append(Int32(0))
    }

    /// `writeCharSequenceArray` and `writeCharSequenceList`: a count, `-1` for
    /// null, then each.
    mutating func appendCharSequenceArray(_ values: [CharSequence?]?) throws {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for value in values { try appendCharSequence(value) }
    }
}

extension Parcel.Reader {

    /// `TextUtils.CHAR_SEQUENCE_CREATOR`.
    mutating func readCharSequence() throws -> CharSequence? {
        let kind = try readInt32()
        // Java reads no spans after null text.
        guard let string = try readString8() else { return nil }
        return CharSequence(string, spans: kind == 1 ? [] : try readSpans())
    }

    /// The spans of styled text, up to the `0` after them.
    @inline(never)
    private mutating func readSpans() throws -> [CharSequence.Span] {
        var spans = [CharSequence.Span]()
        while case let type = try readInt32(), type != 0 {
            let style = try CharSequence.Span.Style(type: type, from: &self)
            spans.append(CharSequence.Span(
                style, start: try readInt32(), end: try readInt32(), flags: try readInt32()
            ))
        }
        return spans
    }
}
