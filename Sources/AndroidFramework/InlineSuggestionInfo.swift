import Binder

/// `android.view.inputmethod.InlineSuggestionInfo`: what an autofill
/// suggestion is, and how it can look.
///
/// Matches `InlineSuggestionInfo.writeToParcel`, the same on Android 11
/// through 16 but for ``tooltip``, which Android 12 added: a bit for each of
/// the optional fields, then the fields in order.
public struct InlineSuggestionInfo: BinderParcelable, Equatable, Sendable {

    /// `SOURCE_AUTOFILL`: from the user's autofill service.
    public static let autofillSource = "android:autofill"

    /// `SOURCE_PLATFORM`: from the system.
    public static let platformSource = "android:platform"

    /// `TYPE_SUGGESTION`: fills in a value.
    public static let suggestionType = "android:autofill:suggestion"

    /// `TYPE_ACTION`: does something else, such as unlocking the service.
    public static let actionType = "android:autofill:action"

    /// The size and style to show it in.
    public var presentationSpec: InlinePresentationSpec

    /// ``autofillSource`` or ``platformSource``. Java fails on any other.
    public var source: String

    /// The autofill hints of the field, such as `"username"`.
    public var autofillHints: [String]?

    /// ``suggestionType`` or ``actionType``. Java fails on any other.
    public var type: String

    /// Whether to keep it in view while the others scroll.
    public var isPinned: Bool

    /// Explains the suggestion. Android 12 and later.
    public var tooltip: InlineSuggestion? {
        get { tooltips.first }
        set { tooltips = newValue.map { [$0] } ?? [] }
    }

    /// An array, since a suggestion has an info of its own.
    private var tooltips: [InlineSuggestion]

    public init(
        presentationSpec: InlinePresentationSpec, source: String = autofillSource, autofillHints: [String]? = nil,
        type: String = suggestionType, isPinned: Bool = false, tooltip: InlineSuggestion? = nil
    ) {
        self.presentationSpec = presentationSpec
        self.source = source
        self.autofillHints = autofillHints
        self.type = type
        self.isPinned = isPinned
        self.tooltips = tooltip.map { [$0] } ?? []
    }

    private static let hintsBit: Int32 = 0x4
    private static let pinnedBit: Int32 = 0x10
    private static let tooltipBit: Int32 = 0x20

    public init(from reader: inout Parcel.Reader) throws {
        let bits = try reader.readInt32()
        // Java fails on null for each of these.
        guard let spec = try reader.readPresent(InlinePresentationSpec.self), let source = try reader.readString()
        else { throw ParcelError.invalidLength(-1) }
        let hints = bits & Self.hintsBit != 0 ? try reader.readStringArray()?.compactMap { $0 } : nil
        guard let type = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.init(
            presentationSpec: spec, source: source, autofillHints: hints, type: type,
            isPinned: bits & Self.pinnedBit != 0)
        if AndroidRelease.current >= .android12, bits & Self.tooltipBit != 0 {
            tooltip = try reader.readPresent(InlineSuggestion.self)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let tooltip = AndroidRelease.current >= .android12 ? tooltip : nil
        parcel.append(
            (isPinned ? Self.pinnedBit : 0) | (autofillHints == nil ? 0 : Self.hintsBit)
                | (tooltip == nil ? 0 : Self.tooltipBit))
        try parcel.appendPresent(presentationSpec)
        parcel.append(source)
        if let autofillHints { parcel.appendStringArray(autofillHints) }
        parcel.append(type)
        if let tooltip { try parcel.appendPresent(tooltip) }
    }
}
