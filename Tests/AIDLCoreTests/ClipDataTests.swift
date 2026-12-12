@testable import AndroidFramework
import Binder
import Testing

/// `ClipData`, `ClipDescription` and `TextLinks`, as their Java
/// `writeToParcel` writes them.
@Suite struct ClipDataTests {

    private static let sender = BinderStub(descriptor: "android.content.IIntentSender")

    private static func clip(_ release: AndroidRelease) -> ClipData {
        var description = ClipDescription(label: "Photo", mimeTypes: ["image/png", "text/plain"])
        description.timeStamp = 5
        if release >= .android12 {
            description.classificationStatus = 3
            description.entityConfidences = ["url": 0.5]
        }
        var text = ClipData.Item(text: "hi", htmlText: "<b>hi</b>")
        if release >= .android12 {
            text.textLinks = TextLinks(
                fullText: "hi", links: [TextLinks.Link(entityScores: ["url": 0.5], start: 0, end: 2, extras: nil)]
            )
        }
        var link = ClipData.Item(intent: Intent(action: "v"), uri: Uri("content://x/1"))
        if release >= .android15 { link.intentSender = IntentSender(target: sender) }
        return ClipData(description: description, items: [text, link])
    }

    private static func appendClip(_ release: AndroidRelease, to e: inout Parcel) throws {
        e.append(Int32(1)); e.appendString8("Photo")
        e.append(Int32(2)); e.append("image/png"); e.append("text/plain")
        e.append(Int32(-1))  // no extras
        e.append(Int64(5))
        if release >= .android12 {
            e.append(false); e.append(Int32(3))
            try Bundle(["url": .float(0.5)]).write(to: &e)
        }
        e.append(Int32(0))  // no icon
        e.append(Int32(2))
        // A text item.
        e.append(Int32(1)); e.appendString8("hi")
        e.appendString8("<b>hi</b>")
        e.append(Int32(0))  // no intent
        if release >= .android15 { e.append(Int32(0)) }  // no intent sender
        e.append(Int32(0))  // no URI
        if release >= .android12 {
            e.append(Int32(0))  // no activity info
            e.append(Int32(1)); e.append("hi")
            e.append(Int32(1)); e.append(Int32(1))  // one link, present
            e.append(Int32(1)); e.append("url"); e.appendFloat(0.5)
            e.append(Int32(0)); e.append(Int32(2)); e.append(Int32(-1))
            e.append(Int32(-1))  // no extras
        }
        // An intent and URI item.
        e.append(Int32(1)); e.appendString8(nil)
        e.appendString8(nil)
        e.append(Int32(1)); try Intent(action: "v").write(to: &e)
        if release >= .android15 { e.append(Int32(1)); try IntentSender(target: sender).write(to: &e) }
        e.append(Int32(1)); try Uri("content://x/1").write(to: &e)
        if release >= .android12 { e.append(Int32(0)); e.append(Int32(0)) }
    }

    @Test(arguments: AndroidRelease.allCases)
    func matchesJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var expected = Parcel()
            try Self.appendClip(release, to: &expected)
            let clip = Self.clip(release)
            var parcel = Parcel()
            try clip.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
            var reader = parcel.reader()
            #expect(try ClipData(from: &reader) == clip)
            #expect(reader.isAtEnd)
        }
    }

    @Test(arguments: AndroidRelease.allCases)
    func intentCarriesClipData(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            let intent = Intent(action: "a", clipData: Self.clip(release))
            var expected = Parcel()
            expected.appendString8("a")
            expected.append(Int32(0))  // no Uri
            expected.appendString8(nil); expected.appendString8(nil)
            expected.append(Int32(0))  // flags
            if release >= .android15 { expected.append(Int32(0)) }  // extended flags
            expected.appendString8(nil)
            expected.appendNullString()  // no component
            expected.append(Int32(0)); expected.append(Int32(0)); expected.append(Int32(0))
            expected.append(Int32(1)); try Self.appendClip(release, to: &expected)
            expected.append(Int32(-2))  // content user hint
            expected.append(Int32(-1))  // no extras
            if release >= .android13 { expected.append(Int32(0)) }  // no original intent
            if release >= .android16 { expected.append(Int32(0)) }  // no creator token

            var parcel = Parcel()
            try intent.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
            var reader = parcel.reader()
            #expect(try Intent(from: &reader) == intent)
            #expect(reader.isAtEnd)
        }
    }

    @Test func clipWithIconAndExtrasRoundTrips() throws {
        try AndroidRelease.$scoped.withValue(.android16) {
            var description = ClipDescription(label: nil, mimeTypes: [])
            description.extras = PersistableBundle(["k": .string("v")])
            description.isStyledText = true
            var item = ClipData.Item(text: "x")
            item.activityInfo = ActivityInfo()
            let icon = Bitmap(colorType: 4, width: 1, height: 1, rowBytes: 4, pixels: .bytes([1, 2, 3, 4]))
            let clip = ClipData(description: description, items: [item], icon: icon)
            var parcel = Parcel()
            try clip.write(to: &parcel)
            var reader = parcel.reader()
            #expect(try ClipData(from: &reader) == clip)
            #expect(reader.isAtEnd)
        }
    }

    @Test func styledTextCannotBeRead() throws {
        var parcel = Parcel()
        parcel.append(Int32(0)); parcel.appendString8("styled")  // a Spanned label
        var reader = parcel.reader()
        #expect(throws: ParcelError.self) { try ClipDescription(from: &reader) }
    }
}
