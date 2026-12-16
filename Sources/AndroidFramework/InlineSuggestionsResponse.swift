import Binder

/// `android.view.inputmethod.InlineSuggestionsResponse`: autofill suggestions
/// for a keyboard to show.
///
/// Matches `InlineSuggestionsResponse.writeToParcel`, unchanged from Android
/// 11 through 16.
public struct InlineSuggestionsResponse: BinderParcelable, Equatable, Sendable {

    public var inlineSuggestions: [InlineSuggestion]

    public init(inlineSuggestions: [InlineSuggestion]) {
        self.inlineSuggestions = inlineSuggestions
    }

    public init(from reader: inout Parcel.Reader) throws {
        inlineSuggestions = try reader.readParcelableArray(InlineSuggestion.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        // `writeParcelableList` writes the same as `writeParcelableArray`.
        try parcel.appendParcelableArray(inlineSuggestions)
    }
}
