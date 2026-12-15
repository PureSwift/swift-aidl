import Binder

public extension CharSequence.Span {

    /// How a span styles its text: each `ParcelableSpan` that `TextUtils`
    /// reads, with the fields its `writeToParcelInternal` writes.
    ///
    /// Colors are ARGB, and sizes are pixels unless noted.
    enum Style: Equatable, Sendable {

        /// `AlignmentSpan.Standard`.
        case alignment(Alignment)
        case foregroundColor(Int32)
        /// `RelativeSizeSpan`: how many times larger the text is.
        case relativeSize(Float)
        case scaleX(Float)
        case strikethrough
        case underline
        /// `StyleSpan`: `Typeface.BOLD` (`1`), `ITALIC` (`2`) or both (`3`).
        /// The weight adjustment is written from Android 12L; `Int32.max` is
        /// none.
        case typefaceStyle(Int32, fontWeightAdjustment: Int32 = .max)
        /// `BulletSpan`. Without a color, the bullet has the text's.
        case bullet(gapWidth: Int32 = 2, color: Int32? = nil, radius: Int32 = 4)
        case quote(color: Int32 = Int32(bitPattern: 0xFF00_00FF), stripeWidth: Int32 = 2, gapWidth: Int32 = 2)
        /// `LeadingMarginSpan.Standard`: the indents of a paragraph's first
        /// line and of the others.
        case leadingMargin(first: Int32, rest: Int32)
        /// `URLSpan`: a link.
        case url(String?)
        case backgroundColor(Int32)
        /// `TypefaceSpan`: a font family, such as `"monospace"`.
        case typeface(family: String?, Typeface = Typeface())
        case superscript
        case `subscript`
        case absoluteSize(Int32, isDIP: Bool = false)
        indirect case textAppearance(TextAppearance)
        /// `Annotation`: a key and value for apps to use as they like.
        case annotation(key: String?, value: String?)
        indirect case suggestion(Suggestion)
        case spellCheck(isInProgress: Bool)
        case suggestionRange(backgroundColor: Int32)
        /// `EasyEditSpan`: text that can be deleted in one step.
        case easyEdit(PendingIntent?, isDeleteEnabled: Bool)
        case locale(LocaleList)
        /// `TtsSpan`: how to read the text aloud, such as
        /// `"android.type.telephone"` with its arguments.
        case textToSpeech(type: String?, arguments: PersistableBundle?)
        /// `AccessibilityClickableSpan`, by the ID of the span it stands for.
        case accessibilityClickable(id: Int32)
        case accessibilityURL(String?, clickableID: Int32)
        /// `LineBackgroundSpan.Standard`.
        case lineBackground(color: Int32)
        /// `LineHeightSpan.Standard`.
        case lineHeight(Int32)
        /// `AccessibilityReplacementSpan`: what to read in place of the text.
        indirect case accessibilityReplacement(CharSequence?)
        /// From Android 15.
        case lineBreakConfig(LineBreakConfig?)
        /// Keeps writing tools from changing the text. From Android 16.
        case noWritingTools
    }
}

// MARK: - Fields

public extension CharSequence.Span {

    /// `Layout.Alignment`, written by name.
    enum Alignment: String, Sendable, CaseIterable {
        case normal = "ALIGN_NORMAL"
        case opposite = "ALIGN_OPPOSITE"
        case center = "ALIGN_CENTER"
        case left = "ALIGN_LEFT"
        case right = "ALIGN_RIGHT"
    }

    /// A `Typeface` as `LeakyTypefaceStorage` writes it: the process that
    /// holds it and its number there. Other processes read it as none.
    struct Typeface: Hashable, Sendable {
        public var processID: Int32
        public var id: Int32

        /// No typeface, by default: no process has the ID `0`.
        public init(processID: Int32 = 0, id: Int32 = 0) {
            self.processID = processID
            self.id = id
        }
    }

    /// `TextAppearanceSpan`: several styles at once.
    struct TextAppearance: Equatable, Sendable {
        public var family: String?
        /// `Typeface.BOLD` (`1`), `ITALIC` (`2`) or both.
        public var style: Int32 = 0
        /// `-1` to keep the text's.
        public var textSize: Int32 = -1
        public var textColor: ColorStateList?
        public var linkColor: ColorStateList?
        public var typeface = Typeface()
        /// `-1` to keep the text's.
        public var fontWeight: Int32 = -1
        public var locales: LocaleList?
        public var shadowRadius: Float = 0
        public var shadowDx: Float = 0
        public var shadowDy: Float = 0
        public var shadowColor: Int32 = 0
        public var hasElegantTextHeight = false
        public var elegantTextHeight = false
        public var hasLetterSpacing = false
        public var letterSpacing: Float = 0
        public var fontFeatureSettings: String?
        public var fontVariationSettings: String?

        public init() {}
    }

    /// `SuggestionSpan`: replacements a keyboard or spell checker offers.
    struct Suggestion: Equatable, Sendable {
        public var suggestions: [String?]?
        /// `SuggestionSpan.FLAG_*`.
        public var flags: Int32 = 0
        /// The locale as Android 6 and earlier name it, such as `"en_US"`.
        public var legacyLocale: String? = ""
        /// The locale, such as `"en-US"`.
        public var languageTag: String? = ""
        /// Java's hash of the suggestions and locales, which tells spans
        /// apart.
        public var hashCode: Int32 = 0
        public var easyCorrectUnderline = Underline()
        public var misspelledUnderline = Underline()
        public var autoCorrectionUnderline = Underline()
        /// Written from Android 12.
        public var grammarErrorUnderline = Underline()

        public init(_ suggestions: [String?]) {
            self.suggestions = suggestions
        }
    }

    /// How a ``Suggestion`` is underlined.
    struct Underline: Hashable, Sendable {
        public var color: Int32
        public var thickness: Float

        public init(color: Int32 = 0, thickness: Float = 0) {
            self.color = color
            self.thickness = thickness
        }
    }

    /// `android.graphics.text.LineBreakConfig`: its `LINE_BREAK_STYLE_*`,
    /// `LINE_BREAK_WORD_STYLE_*` and `HYPHENATION_*`, `-1` for unspecified.
    struct LineBreakConfig: JavaParcelable, Hashable {
        public static var javaClassName: String { "android.graphics.text.LineBreakConfig" }

        public var style: Int32
        public var wordStyle: Int32
        public var hyphenation: Int32

        public init(style: Int32 = -1, wordStyle: Int32 = -1, hyphenation: Int32 = -1) {
            self.style = style
            self.wordStyle = wordStyle
            self.hyphenation = hyphenation
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(
                style: try reader.readInt32(), wordStyle: try reader.readInt32(), hyphenation: try reader.readInt32()
            )
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(style)
            parcel.append(wordStyle)
            parcel.append(hyphenation)
        }
    }
}

// MARK: - Layout

extension CharSequence.Span.Style {

    /// `TextUtils.*_SPAN`.
    var type: Int32 {
        switch self {
        case .alignment: 1
        case .foregroundColor: 2
        case .relativeSize: 3
        case .scaleX: 4
        case .strikethrough: 5
        case .underline: 6
        case .typefaceStyle: 7
        case .bullet: 8
        case .quote: 9
        case .leadingMargin: 10
        case .url: 11
        case .backgroundColor: 12
        case .typeface: 13
        case .superscript: 14
        case .subscript: 15
        case .absoluteSize: 16
        case .textAppearance: 17
        case .annotation: 18
        case .suggestion: 19
        case .spellCheck: 20
        case .suggestionRange: 21
        case .easyEdit: 22
        case .locale: 23
        case .textToSpeech: 24
        case .accessibilityClickable: 25
        case .accessibilityURL: 26
        case .lineBackground: 27
        case .lineHeight: 28
        case .accessibilityReplacement: 29
        case .lineBreakConfig: 30
        case .noWritingTools: 31
        }
    }

    /// The first release that can read the span.
    var firstRelease: AndroidRelease {
        switch self {
        case .lineBreakConfig: .android15
        case .noWritingTools: .android16
        default: .android11
        }
    }

    init(type: Int32, from reader: inout Parcel.Reader) throws {
        switch type {
        case 24:
            self = .textToSpeech(
                type: try reader.readString(), arguments: try reader.readBundle().map { PersistableBundle($0.values) }
            )
        case 29:
            // Text in text, which a sender could repeat without end.
            self = .accessibilityReplacement(try Nesting.deeper(&reader) { try $0.readCharSequence() })
        default:
            self = try Self(flat: type, from: &reader)
        }
    }

    /// A style that holds no other text, read apart from ones that do so that
    /// nesting them takes little stack.
    @inline(never)
    private init(flat type: Int32, from reader: inout Parcel.Reader) throws {
        switch type {
        case 1:
            let name = try reader.readString() ?? ""
            guard let alignment = CharSequence.Span.Alignment(rawValue: name) else {
                throw ParcelableClassError(expected: "a Layout.Alignment", actual: name)
            }
            self = .alignment(alignment)
        case 2: self = .foregroundColor(try reader.readInt32())
        case 3: self = .relativeSize(try reader.readFloat())
        case 4: self = .scaleX(try reader.readFloat())
        case 5: self = .strikethrough
        case 6: self = .underline
        case 7:
            let style = try reader.readInt32()
            self = AndroidRelease.current >= .android12L
                ? .typefaceStyle(style, fontWeightAdjustment: try reader.readInt32()) : .typefaceStyle(style)
        case 8:
            let gapWidth = try reader.readInt32(), hasColor = try reader.readInt32() != 0
            let color = try reader.readInt32()
            self = .bullet(gapWidth: gapWidth, color: hasColor ? color : nil, radius: try reader.readInt32())
        case 9:
            self = .quote(
                color: try reader.readInt32(), stripeWidth: try reader.readInt32(), gapWidth: try reader.readInt32()
            )
        case 10: self = .leadingMargin(first: try reader.readInt32(), rest: try reader.readInt32())
        case 11: self = .url(try reader.readString())
        case 12: self = .backgroundColor(try reader.readInt32())
        case 13: self = .typeface(family: try reader.readString(), try CharSequence.Span.Typeface(from: &reader))
        case 14: self = .superscript
        case 15: self = .subscript
        case 16: self = .absoluteSize(try reader.readInt32(), isDIP: try reader.readInt32() != 0)
        case 17: self = .textAppearance(try CharSequence.Span.TextAppearance(from: &reader))
        case 18: self = .annotation(key: try reader.readString(), value: try reader.readString())
        case 19: self = .suggestion(try CharSequence.Span.Suggestion(from: &reader))
        case 20: self = .spellCheck(isInProgress: try reader.readInt32() != 0)
        case 21: self = .suggestionRange(backgroundColor: try reader.readInt32())
        case 22:
            self = .easyEdit(try reader.readParcelable(PendingIntent.self), isDeleteEnabled: try reader.readByte() == 1)
        case 23: self = .locale(try LocaleList(from: &reader))
        case 25: self = .accessibilityClickable(id: try reader.readInt32())
        case 26: self = .accessibilityURL(try reader.readString(), clickableID: try reader.readInt32())
        case 27: self = .lineBackground(color: try reader.readInt32())
        case 28: self = .lineHeight(try reader.readInt32())
        case 30 where AndroidRelease.current >= .android15:
            self = .lineBreakConfig(try reader.readParcelable(CharSequence.Span.LineBreakConfig.self))
        case 31 where AndroidRelease.current >= .android16: self = .noWritingTools
        default: throw CharSequence.UnknownSpanError(type: type)
        }
    }

    /// The fields alone, without the type.
    func write(to parcel: inout Parcel) throws {
        switch self {
        case let .accessibilityReplacement(text): try parcel.appendCharSequence(text)
        case let .textToSpeech(type, arguments):
            parcel.appendOptionalString(type)
            try parcel.appendBundle(arguments.map { Bundle($0.values) })
        default: try writeFlat(to: &parcel)
        }
    }

    /// How many bytes the fields take.
    func encodedSize() throws -> Int {
        var fields = Parcel()
        switch self {
        case let .accessibilityReplacement(text): return try CharSequence.encodedSize(of: text)
        case let .textToSpeech(type, arguments):
            fields.appendOptionalString(type)
            return fields.count + (try arguments.map { try Bundle($0.values).encodedSize() } ?? 4)
        default:
            try writeFlat(to: &fields)
            return fields.count
        }
    }

    @inline(never)
    private func writeFlat(to parcel: inout Parcel) throws {
        switch self {
        case let .alignment(alignment): parcel.append(alignment.rawValue)
        case let .relativeSize(value), let .scaleX(value): parcel.appendFloat(value)
        case .strikethrough, .underline, .superscript, .subscript, .noWritingTools: break
        case let .typefaceStyle(style, adjustment):
            parcel.append(style)
            if AndroidRelease.current >= .android12L { parcel.append(adjustment) }
        case let .bullet(gapWidth, color, radius):
            parcel.append(gapWidth)
            parcel.append(Int32(color == nil ? 0 : 1))
            parcel.append(color ?? 0)
            parcel.append(radius)
        case let .quote(color, stripeWidth, gapWidth):
            parcel.append(color)
            parcel.append(stripeWidth)
            parcel.append(gapWidth)
        case let .leadingMargin(first, rest):
            parcel.append(first)
            parcel.append(rest)
        case let .url(url): parcel.appendOptionalString(url)
        case let .typeface(family, typeface):
            parcel.appendOptionalString(family)
            typeface.write(to: &parcel)
        case let .absoluteSize(size, isDIP):
            parcel.append(size)
            parcel.append(Int32(isDIP ? 1 : 0))
        case let .textAppearance(appearance): try appearance.write(to: &parcel)
        case let .annotation(key, value):
            parcel.appendOptionalString(key)
            parcel.appendOptionalString(value)
        case let .suggestion(suggestion): suggestion.write(to: &parcel)
        case let .spellCheck(isInProgress): parcel.append(Int32(isInProgress ? 1 : 0))
        case let .easyEdit(intent, isDeleteEnabled):
            try parcel.appendParcelable(intent)
            parcel.append(byte: isDeleteEnabled ? 1 : 0)
        case let .locale(locales): try locales.write(to: &parcel)
        case let .accessibilityURL(url, id):
            parcel.appendOptionalString(url)
            parcel.append(id)
        case let .foregroundColor(value), let .backgroundColor(value), let .suggestionRange(value),
             let .accessibilityClickable(value), let .lineBackground(value), let .lineHeight(value):
            parcel.append(value)
        case let .lineBreakConfig(config): try parcel.appendParcelable(config)
        case .accessibilityReplacement, .textToSpeech: break  // written by `write(to:)`
        }
    }
}

extension CharSequence.Span.Typeface {

    init(from reader: inout Parcel.Reader) throws {
        self.init(processID: try reader.readInt32(), id: try reader.readInt32())
    }

    func write(to parcel: inout Parcel) {
        parcel.append(processID)
        parcel.append(id)
    }
}

extension CharSequence.Span.TextAppearance {

    init(from reader: inout Parcel.Reader) throws {
        family = try reader.readString()
        style = try reader.readInt32()
        textSize = try reader.readInt32()
        textColor = try reader.readPresent(ColorStateList.self)
        linkColor = try reader.readPresent(ColorStateList.self)
        typeface = try CharSequence.Span.Typeface(from: &reader)
        fontWeight = try reader.readInt32()
        locales = try reader.readParcelable(LocaleList.self)
        shadowRadius = try reader.readFloat()
        shadowDx = try reader.readFloat()
        shadowDy = try reader.readFloat()
        shadowColor = try reader.readInt32()
        hasElegantTextHeight = try reader.readBool()
        elegantTextHeight = try reader.readBool()
        hasLetterSpacing = try reader.readBool()
        letterSpacing = try reader.readFloat()
        fontFeatureSettings = try reader.readString()
        fontVariationSettings = try reader.readString()
    }

    func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(family)
        parcel.append(style)
        parcel.append(textSize)
        try parcel.appendPresent(textColor)
        try parcel.appendPresent(linkColor)
        typeface.write(to: &parcel)
        parcel.append(fontWeight)
        try parcel.appendParcelable(locales)
        parcel.appendFloat(shadowRadius)
        parcel.appendFloat(shadowDx)
        parcel.appendFloat(shadowDy)
        parcel.append(shadowColor)
        parcel.append(hasElegantTextHeight)
        parcel.append(elegantTextHeight)
        parcel.append(hasLetterSpacing)
        parcel.appendFloat(letterSpacing)
        parcel.appendOptionalString(fontFeatureSettings)
        parcel.appendOptionalString(fontVariationSettings)
    }
}

extension CharSequence.Span.Suggestion {

    init(from reader: inout Parcel.Reader) throws {
        suggestions = try reader.readStringArray()
        flags = try reader.readInt32()
        legacyLocale = try reader.readString()
        languageTag = try reader.readString()
        hashCode = try reader.readInt32()
        easyCorrectUnderline = try CharSequence.Span.Underline(from: &reader)
        misspelledUnderline = try CharSequence.Span.Underline(from: &reader)
        autoCorrectionUnderline = try CharSequence.Span.Underline(from: &reader)
        if AndroidRelease.current >= .android12 {
            grammarErrorUnderline = try CharSequence.Span.Underline(from: &reader)
        }
    }

    func write(to parcel: inout Parcel) {
        parcel.appendStringArray(suggestions)
        parcel.append(flags)
        parcel.appendOptionalString(legacyLocale)
        parcel.appendOptionalString(languageTag)
        parcel.append(hashCode)
        easyCorrectUnderline.write(to: &parcel)
        misspelledUnderline.write(to: &parcel)
        autoCorrectionUnderline.write(to: &parcel)
        if AndroidRelease.current >= .android12 { grammarErrorUnderline.write(to: &parcel) }
    }
}

extension CharSequence.Span.Underline {

    init(from reader: inout Parcel.Reader) throws {
        self.init(color: try reader.readInt32(), thickness: try reader.readFloat())
    }

    func write(to parcel: inout Parcel) {
        parcel.append(color)
        parcel.appendFloat(thickness)
    }
}
