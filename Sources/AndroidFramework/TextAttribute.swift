import Binder

/// `android.view.inputmethod.TextAttribute`: extra information an input
/// method attaches to the text it commits or composes. Android 13 added it.
///
/// Matches `TextAttribute.writeToParcel`: the text conversion suggestions as a
/// string list, then the extras as a nullable `PersistableBundle`.
public struct TextAttribute: BinderParcelable, Equatable, Sendable {

    /// Suggested conversions of the text, such as kana to kanji.
    public var textConversionSuggestions: [String]

    public var extras: PersistableBundle?

    public init(textConversionSuggestions: [String] = [], extras: PersistableBundle? = nil) {
        self.textConversionSuggestions = textConversionSuggestions
        self.extras = extras
    }

    public init(from reader: inout Parcel.Reader) throws {
        // `createStringArrayList`; a null list or null strings carry nothing.
        self.textConversionSuggestions = try reader.readStringArray()?.compactMap { $0 } ?? []
        self.extras = try reader.readBundle().map { PersistableBundle($0.values) }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStringArray(textConversionSuggestions)
        try parcel.appendBundle(extras.map { Bundle($0.values) })
    }
}
