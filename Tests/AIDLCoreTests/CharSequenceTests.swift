@testable import AndroidFramework
import Binder
import Testing

private typealias Bundle = AndroidFramework.Bundle
private typealias Style = CharSequence.Span.Style

/// Styled text, against what `TextUtils.writeToParcel` and each span's
/// `writeToParcelInternal` write.
@Suite struct CharSequenceTests {

    /// Check a span on `abc`, whose type and fields `fields` writes.
    private func check(
        _ style: Style, _ type: Int32, on releases: [AndroidRelease] = AndroidRelease.allCases,
        sourceLocation: SourceLocation = #_sourceLocation, _ fields: (inout Parcel) throws -> Void = { _ in }
    ) throws {
        for release in releases {
            try AndroidRelease.$scoped.withValue(release) {
                let text = CharSequence("abc", spans: [.init(style, start: 1, end: 3, flags: 0x12)])
                var expected = Parcel()
                expected.append(Int32(0)); expected.appendString8("abc"); expected.append(type)
                try fields(&expected)
                for value: Int32 in [1, 3, 0x12, 0] { expected.append(value) }
                var parcel = Parcel()
                try text.write(to: &parcel)
                #expect(parcel == expected, "\(style), \(release)", sourceLocation: sourceLocation)
                var reader = expected.reader()
                #expect(try CharSequence(from: &reader) == text, "\(release)", sourceLocation: sourceLocation)
                #expect(reader.isAtEnd, "\(release)", sourceLocation: sourceLocation)
                #expect(try CharSequence.encodedSize(of: text) == expected.count, "\(release)", sourceLocation: sourceLocation)
            }
        }
    }

    private static func releases(from first: AndroidRelease) -> [AndroidRelease] {
        AndroidRelease.allCases.filter { $0 >= first }
    }

    private static func releases(before end: AndroidRelease) -> [AndroidRelease] {
        AndroidRelease.allCases.filter { $0 < end }
    }

    @Test func simpleSpansMatchJava() throws {
        try check(.alignment(.center), 1) { $0.append("ALIGN_CENTER") }
        try check(.foregroundColor(-1), 2) { $0.append(Int32(-1)) }
        try check(.relativeSize(1.5), 3) { $0.appendFloat(1.5) }
        try check(.scaleX(2), 4) { $0.appendFloat(2) }
        try check(.strikethrough, 5)
        try check(.underline, 6)
        try check(.leadingMargin(first: 4, rest: 8), 10) { $0.append(Int32(4)); $0.append(Int32(8)) }
        try check(.url("https://example.com"), 11) { $0.append("https://example.com") }
        try check(.url(nil), 11) { $0.appendNullString() }
        try check(.backgroundColor(7), 12) { $0.append(Int32(7)) }
        try check(.superscript, 14)
        try check(.subscript, 15)
        try check(.absoluteSize(12, isDIP: true), 16) { $0.append(Int32(12)); $0.append(Int32(1)) }
        try check(.annotation(key: "k", value: "v"), 18) { $0.append("k"); $0.append("v") }
        try check(.spellCheck(isInProgress: true), 20) { $0.append(Int32(1)) }
        try check(.suggestionRange(backgroundColor: 5), 21) { $0.append(Int32(5)) }
        try check(.locale(LocaleList("en-US,fr-FR")), 23) { $0.appendString8("en-US,fr-FR") }
        try check(.accessibilityClickable(id: 9), 25) { $0.append(Int32(9)) }
        try check(.accessibilityURL("u", clickableID: 9), 26) { $0.append("u"); $0.append(Int32(9)) }
        try check(.lineBackground(color: 3), 27) { $0.append(Int32(3)) }
        try check(.lineHeight(30), 28) { $0.append(Int32(30)) }
    }

    @Test func bulletsAndQuotesMatchJava() throws {
        try check(.bullet(), 8) { for value: Int32 in [2, 0, 0, 4] { $0.append(value) } }
        try check(.bullet(gapWidth: 6, color: -1, radius: 5), 8) { for value: Int32 in [6, 1, -1, 5] { $0.append(value) } }
        try check(.quote(), 9) { for value: Int32 in [Int32(bitPattern: 0xFF00_00FF), 2, 2] { $0.append(value) } }
    }

    /// Android 12L added the weight adjustment.
    @Test func typefaceStylesMatchJava() throws {
        try check(.typefaceStyle(1), 7, on: Self.releases(before: .android12L)) { $0.append(Int32(1)) }
        try check(.typefaceStyle(3, fontWeightAdjustment: 300), 7, on: Self.releases(from: .android12L)) {
            $0.append(Int32(3)); $0.append(Int32(300))
        }
        try check(.typefaceStyle(1), 7, on: Self.releases(from: .android12L)) { $0.append(Int32(1)); $0.append(Int32.max) }
    }

    @Test func typefacesMatchJava() throws {
        try check(.typeface(family: "monospace"), 13) { $0.append("monospace"); $0.append(Int32(0)); $0.append(Int32(0)) }
        try check(.typeface(family: nil, .init(processID: 1234, id: 2)), 13) {
            $0.appendNullString(); $0.append(Int32(1234)); $0.append(Int32(2))
        }
    }

    @Test func textAppearancesMatchJava() throws {
        var plain = CharSequence.Span.TextAppearance()
        plain.family = "sans-serif"
        try check(.textAppearance(plain), 17) {
            $0.append("sans-serif")
            for value: Int32 in [0, -1, 0, 0, 0, 0, -1] { $0.append(value) }
            $0.appendNullString()  // the locales
            for _ in 0 ..< 3 { $0.appendFloat(0) }
            for _ in 0 ..< 4 { $0.append(Int32(0)) }
            $0.appendFloat(0); $0.appendNullString(); $0.appendNullString()
        }
        var full = plain
        full.style = 1; full.textSize = 40
        full.textColor = ColorStateList(stateSpecs: [[]], colors: [-1])
        full.linkColor = ColorStateList(stateSpecs: [[1], []], colors: [2, 3])
        full.typeface = .init(processID: 5, id: 6); full.fontWeight = 700
        full.locales = LocaleList("ja-JP")
        full.shadowRadius = 1; full.shadowDx = 2; full.shadowDy = 3; full.shadowColor = 4
        full.hasElegantTextHeight = true; full.elegantTextHeight = true
        full.hasLetterSpacing = true; full.letterSpacing = 0.5
        full.fontFeatureSettings = "smcp"; full.fontVariationSettings = "'wght' 700"
        try check(.textAppearance(full), 17) {
            $0.append("sans-serif"); $0.append(Int32(1)); $0.append(Int32(40))
            for value: Int32 in [1, 1, 0, 1, -1] { $0.append(value) }
            for value: Int32 in [1, 2, 1, 1, 0, 2, 2, 3] { $0.append(value) }
            for value: Int32 in [5, 6, 700] { $0.append(value) }
            $0.append("android.os.LocaleList"); $0.appendString8("ja-JP")
            for value: Float in [1, 2, 3] { $0.appendFloat(value) }
            for value: Int32 in [4, 1, 1, 1] { $0.append(value) }
            $0.appendFloat(0.5); $0.append("smcp"); $0.append("'wght' 700")
        }
    }

    /// Android 12 added the underline for grammar errors.
    @Test func suggestionsMatchJava() throws {
        var suggestion = CharSequence.Span.Suggestion(["the", nil])
        suggestion.flags = 2; suggestion.legacyLocale = "en_US"; suggestion.languageTag = "en-US"; suggestion.hashCode = 77
        suggestion.easyCorrectUnderline = .init(color: 1, thickness: 1)
        suggestion.misspelledUnderline = .init(color: 2, thickness: 2)
        suggestion.autoCorrectionUnderline = .init(color: 3, thickness: 3)
        func fields(_ parcel: inout Parcel) {
            parcel.append(Int32(2)); parcel.append("the"); parcel.appendNullString()
            parcel.append(Int32(2)); parcel.append("en_US"); parcel.append("en-US"); parcel.append(Int32(77))
            for value: Int32 in 1 ... 3 { parcel.append(value); parcel.appendFloat(Float(value)) }
        }
        try check(.suggestion(suggestion), 19, on: Self.releases(before: .android12), fields)
        suggestion.grammarErrorUnderline = .init(color: 4, thickness: 4)
        try check(.suggestion(suggestion), 19, on: Self.releases(from: .android12)) {
            fields(&$0); $0.append(Int32(4)); $0.appendFloat(4)
        }
    }

    @Test func easyEditsMatchJava() throws {
        let intent = PendingIntent(target: BinderStub(descriptor: "i"))
        try check(.easyEdit(intent, isDeleteEnabled: true), 22) {
            $0.append("android.app.PendingIntent"); $0.appendStrongBinder(intent.target); $0.append(Int32(1))
        }
        try check(.easyEdit(nil, isDeleteEnabled: false), 22) { $0.appendNullString(); $0.append(Int32(0)) }
    }

    @Test func spokenTextMatchesJava() throws {
        let arguments = PersistableBundle(["android.arg.number": .string("5")])
        try check(.textToSpeech(type: "android.type.cardinal", arguments: arguments), 24) {
            $0.append("android.type.cardinal"); try arguments.write(to: &$0)
        }
        try check(.textToSpeech(type: "t", arguments: nil), 24) { $0.append("t"); $0.append(Int32(-1)) }
        let replacement = CharSequence("x", spans: [.init(.underline, start: 0, end: 1, flags: 0)])
        try check(.accessibilityReplacement(replacement), 29) {
            $0.append(Int32(0)); $0.appendString8("x")
            for value: Int32 in [6, 0, 1, 0, 0] { $0.append(value) }
        }
        try check(.accessibilityReplacement(nil), 29) { $0.append(Int32(1)); $0.append(Int32(-1)) }
    }

    @Test func newerSpansMatchJava() throws {
        try check(.lineBreakConfig(.init(style: 2, wordStyle: 1, hyphenation: 0)), 30, on: Self.releases(from: .android15)) {
            $0.append("android.graphics.text.LineBreakConfig")
            for value: Int32 in [2, 1, 0] { $0.append(value) }
        }
        try check(.lineBreakConfig(nil), 30, on: Self.releases(from: .android15)) { $0.appendNullString() }
        try check(.noWritingTools, 31, on: Self.releases(from: .android16))
    }

    /// Java throws on a span type it does not have, so these are not sent.
    @Test(arguments: AndroidRelease.allCases)
    func leavesOutSpansTheReleaseLacks(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            let bold = CharSequence.Span(.typefaceStyle(1), start: 0, end: 1)
            let newer: [CharSequence.Span] = [
                .init(.lineBreakConfig(nil), start: 0, end: 1), .init(.noWritingTools, start: 0, end: 1),
            ]
            var parcel = Parcel()
            try CharSequence("a", spans: [newer[0], bold, newer[1]]).write(to: &parcel)
            var reader = parcel.reader()
            var kept = [bold]
            if release >= .android15 { kept.insert(newer[0], at: 0) }
            if release >= .android16 { kept.append(newer[1]) }
            #expect(try CharSequence(from: &reader).spans == kept)

            // Without any left, the text is unstyled.
            if release < .android15 {
                var unstyled = Parcel(), expected = Parcel()
                try CharSequence("a", spans: newer).write(to: &unstyled)
                try CharSequence("a").write(to: &expected)
                #expect(unstyled == expected)
            }
            for type: Int32 in release < .android15 ? [30, 31, 32] : release < .android16 ? [31, 32] : [32] {
                var unknown = Parcel()
                unknown.append(Int32(0)); unknown.appendString8("a"); unknown.append(type)
                var reader = unknown.reader()
                #expect(throws: CharSequence.UnknownSpanError(type: type)) { try CharSequence(from: &reader) }
            }
        }
    }

    @Test func readsOtherFormsAsJavaDoes() throws {
        // Null text ends there, even when styled.
        for kind: Int32 in [0, 1] {
            var parcel = Parcel()
            parcel.append(kind); parcel.append(Int32(-1))
            var reader = parcel.reader()
            #expect(try reader.readCharSequence() == nil)
            #expect(reader.isAtEnd)
        }
        // A `Spanned` without spans.
        var parcel = Parcel()
        parcel.append(Int32(0)); parcel.appendString8("a"); parcel.append(Int32(0))
        var reader = parcel.reader()
        #expect(try CharSequence(from: &reader) == "a")
        #expect(reader.isAtEnd)
        // Spans that end early, and an alignment that does not exist.
        var short = Parcel()
        short.append(Int32(0)); short.appendString8("a"); short.append(Int32(6))
        reader = short.reader()
        #expect(throws: ParcelError.self) { try CharSequence(from: &reader) }
        var alignment = Parcel()
        alignment.append(Int32(0)); alignment.appendString8("a"); alignment.append(Int32(1)); alignment.append("ALIGN_UP")
        reader = alignment.reader()
        #expect(throws: ParcelableClassError.self) { try CharSequence(from: &reader) }
    }

    /// Java counts UTF-16 code units.
    @Test func addsSpansByRange() {
        var text: CharSequence = "👋 hi"
        text.addSpan(.underline)
        text.addSpan(.typefaceStyle(1), in: text.string.firstRange(of: "hi"))
        #expect(text.spans == [
            .init(.underline, start: 0, end: 5), .init(.typefaceStyle(1), start: 3, end: 5),
        ])
        #expect(text != "👋 hi")
        #expect(text.string == "👋 hi")
    }

    /// Types that hold text keep its styles.
    @Test(arguments: AndroidRelease.allCases)
    func valuesKeepStyles(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            func check<T: BinderParcelable & Equatable>(_ value: T) throws {
                var parcel = Parcel()
                try value.write(to: &parcel)
                var reader = parcel.reader()
                #expect(try T(from: &reader) == value)
                #expect(reader.isAtEnd)
            }
            var text: CharSequence = "styled"
            text.addSpan(.foregroundColor(-65536))
            text.addSpan(.easyEdit(PendingIntent(target: BinderStub(descriptor: "i")), isDeleteEnabled: true))
            try check(Bundle(["a": .charSequence(text), "b": .charSequenceArray([text, nil, "plain"])]))
            try check(ClipData(description: ClipDescription(label: text, mimeTypes: []), items: [.init(text: text)]))
            let views = RemoteViews(application: ApplicationInfo(), layoutId: 1, actions: [
                .call(viewId: 1, method: "setText", .text(text)),
            ])
            try check(views)
            var notification = AndroidFramework.Notification(channelId: "c")
            notification.tickerText = text
            notification.extras = Bundle(["android.title": .charSequence(text)])
            notification.contentView = views
            try check(notification)
        }
    }
}
