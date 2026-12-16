import Binder

/// `android.view.textclassifier.TextClassifierEvent`: something that happened
/// to a result of a text classifier.
///
/// Matches `TextClassifierEvent.writeToParcel`, unchanged from Android 11
/// through 16: a number for the subclass, its category, the fields that all
/// of them have, then those of the subclass.
public struct TextClassifierEvent: BinderParcelable, Equatable, Sendable {

    /// The Java subclass, and the fields only it has.
    public var kind: Kind

    /// `TextClassifierEvent.TYPE_*`.
    public var type: Int32

    /// `TextClassifier.TYPE_*`, such as `"url"`, the likeliest first.
    public var entityTypes: [String] = []

    public var context: TextClassificationContext?

    /// The classifier result that this follows from.
    public var resultId: String?

    public var eventIndex: Int32 = 0
    public var scores: [Float] = []
    public var modelName: String?

    /// Which of the suggested actions this is about.
    public var actionIndices: [Int32] = []

    /// The language tag.
    public var locale: String?

    public var extras: Bundle? = Bundle()

    public init(kind: Kind, type: Int32) {
        self.kind = kind
        self.type = type
    }

    /// The subclass of `TextClassifierEvent`.
    public enum Kind: Hashable, Sendable {

        /// `TextSelectionEvent`, whose indices are in words from where the
        /// selection first started.
        case textSelection(
            wordStart: Int32 = 0, wordEnd: Int32 = 0, suggestedWordStart: Int32 = 0, suggestedWordEnd: Int32 = 0)

        /// `TextLinkifyEvent`.
        case textLinkify

        /// `ConversationActionsEvent`.
        case conversationActions

        /// `LanguageDetectionEvent`.
        case languageDetection

        /// `TextClassifierEvent.CATEGORY_*`, which Java also uses as the
        /// number of the subclass.
        public var category: Int32 {
            switch self {
            case .textSelection: 1
            case .textLinkify: 2
            case .conversationActions: 3
            case .languageDetection: 4
            }
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        switch try reader.readInt32() {
        case 1: kind = .textSelection()
        case 2: kind = .textLinkify
        case 3: kind = .conversationActions
        case 4: kind = .languageDetection
        case let token: throw ParcelError.invalidLength(token)
        }
        // The category, which the subclass decides.
        _ = try reader.readInt32()
        type = try reader.readInt32()
        entityTypes = try reader.readStringArray()?.compactMap { $0 } ?? []
        context = try reader.readParcelable(TextClassificationContext.self)
        resultId = try reader.readString()
        eventIndex = try reader.readInt32()
        scores = try reader.readCountedFloatArray()
        modelName = try reader.readString()
        actionIndices = try reader.readInt32Array() ?? []
        locale = try reader.readString()
        extras = try reader.readBundle()
        if case .textSelection = kind {
            kind = .textSelection(
                wordStart: try reader.readInt32(), wordEnd: try reader.readInt32(),
                suggestedWordStart: try reader.readInt32(), suggestedWordEnd: try reader.readInt32())
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(kind.category)
        parcel.append(kind.category)
        parcel.append(type)
        parcel.appendStringArray(entityTypes)
        try parcel.appendParcelable(context)
        parcel.appendOptionalString(resultId)
        parcel.append(eventIndex)
        parcel.appendCountedFloatArray(scores)
        parcel.appendOptionalString(modelName)
        parcel.appendInt32Array(actionIndices)
        parcel.appendOptionalString(locale)
        try parcel.appendBundle(extras)
        if case let .textSelection(wordStart, wordEnd, suggestedWordStart, suggestedWordEnd) = kind {
            for index in [wordStart, wordEnd, suggestedWordStart, suggestedWordEnd] { parcel.append(index) }
        }
    }
}
