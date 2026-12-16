@testable import AndroidFramework
import Binder
import Testing

/// The `android.view.textclassifier` types, against field lists taken from
/// each release's Java `writeToParcel`.
@Suite struct TextClassifierTypeTests {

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

    private static func longs(_ values: Int64..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func floats(_ values: Float..., to parcel: inout Parcel) {
        for value in values { parcel.append(Int32(bitPattern: value.bitPattern)) }
    }

    private static func doubles(_ values: Double..., to parcel: inout Parcel) {
        for value in values { parcel.append(Int64(bitPattern: value.bitPattern)) }
    }

    private static func strings(_ values: String?..., to parcel: inout Parcel) {
        for value in values { if let value { parcel.append(value) } else { parcel.appendNullString() } }
    }

    /// A `writeStringArray` or `writeStringList`.
    private static func list(_ values: [String], to parcel: inout Parcel) {
        parcel.append(Int32(values.count))
        for value in values { parcel.append(value) }
    }

    /// A `writeFloatArray` or `writeIntArray`.
    private static func array(_ values: [Float], to parcel: inout Parcel) {
        parcel.append(Int32(values.count))
        for value in values { floats(value, to: &parcel) }
    }

    private static func array(_ values: [Int32], to parcel: inout Parcel) {
        parcel.append(Int32(values.count))
        for value in values { parcel.append(value) }
    }

    /// `writeString8`: the byte count, then UTF-8 with a terminator, padded to
    /// four bytes.
    private static func utf8(_ strings: String?..., to parcel: inout Parcel) {
        for string in strings {
            guard let string else {
                parcel.append(Int32(-1))
                continue
            }
            var bytes = Array(string.utf8)
            parcel.append(Int32(bytes.count))
            bytes.append(0)
            while !bytes.count.isMultiple(of: 4) { bytes.append(0) }
            for i in stride(from: 0, to: bytes.count, by: 4) {
                let word = (0 ..< 4).reduce(UInt32(0)) { $0 | UInt32(bytes[i + $1]) << (8 * UInt32($1)) }
                parcel.append(Int32(bitPattern: word))
            }
        }
    }

    private static let package = "android.view.textclassifier."
    private static let extras = Bundle(["key": .string("value")])
    private static let metadata = SystemTextClassifierMetadata(
        callingPackageName: "com.example", userId: 10, useDefaultTextClassifier: true)

    private static func writeMetadata(to p: inout Parcel) {
        strings(package + "SystemTextClassifierMetadata", "com.example", to: &p)
        ints(10, 1, to: &p)
    }

    private static func writeLocales(to p: inout Parcel) {
        strings("android.os.LocaleList", to: &p)
        utf8("en-US,fr", to: &p)
    }

    /// `TextUtils.writeToParcel` of text without styles.
    private static func write(text: String, to p: inout Parcel) {
        ints(1, to: &p)
        utf8(text, to: &p)
    }

    // MARK: - Requests

    @Test func classificationRequest() throws {
        var request = TextClassification.Request(
            text: "call me", startIndex: 1, endIndex: 2, defaultLocales: LocaleList("en-US,fr"), referenceTime: "time")
        request.extras = Self.extras
        request.systemTextClassifierMetadata = Self.metadata
        try Self.check(request, from: .android11) { p, _ in
            Self.write(text: "call me", to: &p)
            Self.ints(1, 2, to: &p)
            Self.writeLocales(to: &p)
            Self.strings("time", to: &p)
            try p.appendBundle(Self.extras)
            Self.writeMetadata(to: &p)
        }
        try Self.check(
            TextClassification.Request(text: "a", startIndex: 0, endIndex: 1), from: .android11
        ) { p, _ in
            Self.write(text: "a", to: &p)
            Self.ints(0, 1, to: &p)
            Self.strings(nil, nil, to: &p)
            try p.appendBundle(Bundle())
            Self.strings(nil, to: &p)
        }
    }

    @Test func selectionRequest() throws {
        var request = TextSelection.Request(
            text: "call me", startIndex: 1, endIndex: 2, defaultLocales: LocaleList("en-US,fr"),
            includeTextClassification: true)
        request.extras = Self.extras
        request.systemTextClassifierMetadata = Self.metadata
        try Self.check(request, from: .android11) { p, release in
            Self.write(text: "call me", to: &p)
            Self.ints(1, 2, to: &p)
            Self.writeLocales(to: &p)
            try p.appendBundle(Self.extras)
            Self.writeMetadata(to: &p)
            if release >= .android12 { Self.ints(1, to: &p) }
        }
    }

    @Test func languageRequest() throws {
        var request = TextLanguage.Request(text: "bonjour")
        request.extras = Self.extras
        request.systemTextClassifierMetadata = Self.metadata
        try Self.check(request, from: .android11) { p, _ in
            Self.write(text: "bonjour", to: &p)
            try p.appendBundle(Self.extras)
            Self.writeMetadata(to: &p)
        }
    }

    private static let config = TextClassifier.EntityConfig(
        includedTypes: ["url"], excludedTypes: ["phone", "email"], hints: ["hint"],
        includeTypesFromTextClassifier: false)

    private static func writeConfig(to p: inout Parcel) {
        strings(package + "TextClassifier$EntityConfig", to: &p)
        list(["url"], to: &p)
        list(["phone", "email"], to: &p)
        list(["hint"], to: &p)
        ints(0, to: &p)
    }

    @Test func linksRequest() throws {
        var request = TextLinks.Request(
            text: "example.com", defaultLocales: LocaleList("en-US,fr"), entityConfig: Self.config,
            referenceTime: "time")
        request.extras = Self.extras
        request.systemTextClassifierMetadata = Self.metadata
        try Self.check(request, from: .android11) { p, _ in
            Self.strings("example.com", to: &p)
            Self.writeLocales(to: &p)
            Self.writeConfig(to: &p)
            try p.appendBundle(Self.extras)
            Self.strings("time", to: &p)
            Self.writeMetadata(to: &p)
        }
    }

    @Test func conversationRequest() throws {
        var message = ConversationActions.Message(
            author: Person(name: "Ada", key: "key"), text: "where are you?", referenceTime: "time")
        message.extras = Self.extras
        var request = ConversationActions.Request(
            conversation: [message, ConversationActions.Message(author: nil)], entityConfig: Self.config,
            maxSuggestions: 3, hints: ["in_app"])
        request.systemTextClassifierMetadata = Self.metadata
        try Self.check(request, from: .android11) { p, _ in
            Self.ints(2, to: &p)
            Self.strings(Self.package + "ConversationActions$Message", "android.app.Person", to: &p)
            try Person(name: "Ada", key: "key").write(to: &p)
            Self.ints(1, to: &p)
            Self.strings("time", to: &p)
            Self.write(text: "where are you?", to: &p)
            try p.appendBundle(Self.extras)
            Self.strings(Self.package + "ConversationActions$Message", nil, to: &p)
            Self.ints(0, to: &p)
            // No text, as `TextUtils.writeToParcel` writes it.
            Self.ints(1, -1, to: &p)
            try p.appendBundle(Bundle())
            Self.writeConfig(to: &p)
            Self.ints(3, to: &p)
            Self.list(["in_app"], to: &p)
            try p.appendBundle(Bundle())
            Self.writeMetadata(to: &p)
        }
    }

    // MARK: - Events

    private static var context: TextClassificationContext {
        TextClassificationContext(
            packageName: "com.example", widgetType: "textview", widgetVersion: "1",
            systemTextClassifierMetadata: metadata)
    }

    private static func writeContext(to p: inout Parcel) {
        strings("com.example", "textview", "1", to: &p)
        writeMetadata(to: &p)
    }

    @Test func classificationContext() throws {
        try Self.check(Self.context, from: .android11) { p, _ in Self.writeContext(to: &p) }
    }

    @Test func selectionEvent() throws {
        let token = BinderStub(descriptor: "token")
        var event = SelectionEvent(absoluteStart: 1, absoluteEnd: 2, eventType: 101, entityType: "url")
        event.widgetVersion = "3"
        event.packageName = "com.example"
        event.widgetType = "textview"
        event.invocationMethod = 4
        event.resultId = "result"
        event.eventTime = 5
        event.durationSinceSessionStart = 6
        event.durationSincePreviousEvent = 7
        event.eventIndex = 8
        event.sessionId = TextClassificationSessionId(value: "session", token: token)
        event.start = 9
        event.end = 10
        event.smartStart = 11
        event.smartEnd = 12
        event.systemTextClassifierMetadata = Self.metadata
        try Self.check(event, from: .android11) { p, _ in
            Self.ints(1, 2, 101, to: &p)
            Self.strings("url", to: &p)
            Self.ints(1, to: &p)
            Self.strings("3", "com.example", "textview", to: &p)
            Self.ints(4, to: &p)
            Self.strings("result", to: &p)
            Self.longs(5, 6, 7, to: &p)
            Self.ints(8, 1, to: &p)
            Self.strings("session", to: &p)
            p.appendStrongBinder(token)
            Self.ints(9, 10, 11, 12, to: &p)
            Self.writeMetadata(to: &p)
        }
    }

    @Test func selectionEventWithoutOptionalFields() throws {
        try Self.check(SelectionEvent(absoluteStart: 0, absoluteEnd: 1, eventType: 1), from: .android11) { p, _ in
            Self.ints(0, 1, 1, to: &p)
            Self.strings("", to: &p)
            Self.ints(0, to: &p)
            Self.strings("", "", to: &p)
            Self.ints(0, to: &p)
            Self.strings(nil, to: &p)
            Self.longs(0, 0, 0, to: &p)
            Self.ints(0, 0, 0, 0, 0, 0, to: &p)
            Self.strings(nil, to: &p)
        }
    }

    @Test(arguments: [
        (TextClassifierEvent.Kind.textSelection(
            wordStart: 1, wordEnd: 2, suggestedWordStart: 3, suggestedWordEnd: 4), Int32(1)),
        (.textLinkify, 2), (.conversationActions, 3), (.languageDetection, 4),
    ]) func classifierEvent(kind: TextClassifierEvent.Kind, number: Int32) throws {
        var event = TextClassifierEvent(kind: kind, type: 13)
        event.entityTypes = ["url", "other"]
        event.context = Self.context
        event.resultId = "result"
        event.eventIndex = 5
        event.scores = [0.5, 0.25]
        event.modelName = "model"
        event.actionIndices = [6, 7]
        event.locale = "en"
        event.extras = Self.extras
        try Self.check(event, from: .android11) { p, _ in
            Self.ints(number, number, 13, to: &p)
            Self.list(["url", "other"], to: &p)
            Self.strings(Self.package + "TextClassificationContext", to: &p)
            Self.writeContext(to: &p)
            Self.strings("result", to: &p)
            Self.ints(5, 2, to: &p)
            Self.array([Float(0.5), 0.25], to: &p)
            Self.strings("model", to: &p)
            Self.array([Int32(6), 7], to: &p)
            Self.strings("en", to: &p)
            try p.appendBundle(Self.extras)
            if number == 1 { Self.ints(1, 2, 3, 4, to: &p) }
        }
    }

    @Test func unknownClassifierEventIsRejected() {
        var parcel = Parcel()
        Self.ints(5, 5, 1, to: &parcel)
        var reader = parcel.reader()
        #expect(throws: ParcelError.invalidLength(5)) { try TextClassifierEvent(from: &reader) }
    }
}
