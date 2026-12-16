@testable import AndroidFramework
import Binder
import Testing

/// The `android.view.inputmethod` types for text, content and inline
/// suggestions, against field lists taken from each release's Java
/// `writeToParcel`.
@Suite struct InputMethodTypeTests {

    /// Writes as `expected` on each release from the one that added the type,
    /// and reads back to what writes the same. On Android 16 it is equal too.
    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, from first: AndroidRelease, sourceLocation: SourceLocation = #_sourceLocation,
        expected: (inout Parcel, AndroidRelease) throws -> Void
    ) throws {
        for release in AndroidRelease.allCases where release >= first {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expectedParcel = Parcel(), parcel = Parcel(), again = Parcel()
                try expected(&expectedParcel, release)
                try value.write(to: &parcel)
                #expect(parcel == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                var reader = expectedParcel.reader()
                let read = try T(from: &reader)
                #expect(reader.isAtEnd, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                try read.write(to: &again)
                #expect(again == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                if release == .android16 { #expect(read == value, sourceLocation: sourceLocation) }
            }
        }
    }

    private static func ints(_ values: Int32..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func strings(_ values: String?..., to parcel: inout Parcel) {
        for value in values { if let value { parcel.append(value) } else { parcel.appendNullString() } }
    }

    private static let binder = BinderStub(descriptor: "b")

    @Test func correctionInfo() throws {
        let info = CorrectionInfo(offset: 4, oldText: "teh", newText: "the")
        try Self.check(info, from: .android11) { p, _ in
            Self.ints(4, to: &p)
            try p.appendCharSequence("teh")
            try p.appendCharSequence("the")
        }
    }

    @Test func extractedText() throws {
        let text = ExtractedText(
            text: "Hello", startOffset: 1, partialStartOffset: 2, partialEndOffset: 3, selectionStart: 4,
            selectionEnd: 5, flags: ExtractedText.singleLineFlag | ExtractedText.selectingFlag, hint: "Say")
        try Self.check(text, from: .android11) { p, _ in
            try p.appendCharSequence("Hello")
            Self.ints(1, 2, 3, 4, 5, 3, to: &p)
            try p.appendCharSequence("Say")
        }
        try Self.check(ExtractedText(text: nil), from: .android11) { p, _ in
            try p.appendCharSequence(nil)
            Self.ints(0, -1, 0, 0, 0, 0, to: &p)
            try p.appendCharSequence(nil)
        }
        let request = ExtractedTextRequest(token: 1, flags: 2, hintMaxLines: 3, hintMaxChars: 4)
        try Self.check(request, from: .android11) { p, _ in Self.ints(1, 2, 3, 4, to: &p) }
    }

    @Test func inputBinding() throws {
        try Self.check(InputBinding(connectionToken: Self.binder, uid: 10001, pid: 100), from: .android11) { p, _ in
            p.appendStrongBinder(Self.binder)
            Self.ints(10001, 100, to: &p)
        }
    }

    @Test func inputContentInfo() throws {
        let description = ClipDescription(label: "Cat", mimeTypes: ["image/gif"])
        let uri: Uri = "content://com.example/1", link: Uri = "https://example.com"
        let info = InputContentInfo(
            contentUri: uri, contentUriOwnerUserId: 10, description: description, linkUri: link, uriToken: Self.binder)
        try Self.check(info, from: .android11) { p, _ in
            try uri.write(to: &p)
            Self.ints(10, to: &p)
            try description.write(to: &p)
            try link.write(to: &p)
            Self.ints(1, to: &p)
            p.appendStrongBinder(Self.binder)
        }
        try Self.check(InputContentInfo(contentUri: uri, description: description), from: .android11) { p, _ in
            try uri.write(to: &p)
            Self.ints(0, to: &p)
            try description.write(to: &p)
            // No link, and no token.
            Self.ints(0, 0, to: &p)
        }
    }

    // MARK: - Inline suggestions

    private static let spec = InlinePresentationSpec(
        minimumWidth: 1, minimumHeight: 2, maximumWidth: 3, maximumHeight: 4)

    @Test func inlineSuggestionsResponse() throws {
        let tip = InlineSuggestion(
            info: InlineSuggestionInfo(presentationSpec: Self.spec, source: InlineSuggestionInfo.platformSource))
        let suggestion = InlineSuggestion(
            info: InlineSuggestionInfo(
                presentationSpec: Self.spec, autofillHints: ["username"], type: InlineSuggestionInfo.actionType,
                isPinned: true, tooltip: tip),
            contentProvider: Self.binder)
        try Self.check(InlineSuggestionsResponse(inlineSuggestions: [suggestion]), from: .android11) { p, release in
            Self.ints(1, to: &p)
            Self.strings("android.view.inputmethod.InlineSuggestion", to: &p)
            // The provider's bit, and that there is an info.
            Self.ints(2, 1, to: &p)
            // Pinned, with hints and, from Android 12, a tooltip.
            Self.ints(release >= .android12 ? 0x34 : 0x14, 1, to: &p)
            try Self.spec.write(to: &p)
            Self.strings("android:autofill", to: &p)
            Self.ints(1, to: &p)
            Self.strings("username", "android:autofill:action", to: &p)
            if release >= .android12 {
                Self.ints(1, 0, 1, 0, 1, to: &p)
                try Self.spec.write(to: &p)
                Self.strings("android:platform", "android:autofill:suggestion", to: &p)
            }
            p.appendStrongBinder(Self.binder)
        }
        try Self.check(InlineSuggestionsResponse(inlineSuggestions: []), from: .android11) { p, _ in
            Self.ints(0, to: &p)
        }
    }

    /// Java sets a bit for a callback and a tooltip view it had, but sends
    /// nothing for them.
    @Test func inlineSuggestionIgnoresWhatJavaLeavesOut() throws {
        let suggestion = InlineSuggestion(info: InlineSuggestionInfo(presentationSpec: Self.spec))
        var parcel = Parcel()
        Self.ints(0x4 | 0x8, to: &parcel)
        try parcel.appendPresent(suggestion.info)
        var reader = parcel.reader()
        #expect(try InlineSuggestion(from: &reader) == suggestion)
        #expect(reader.isAtEnd)
    }
}
