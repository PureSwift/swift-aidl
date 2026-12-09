@testable import AndroidFramework
import Binder
import Testing

/// `Intent` as each Android release's `Intent.writeToParcel` writes it.
@Suite struct IntentTests {

    /// The fields every layout writes, up to and including the extras, for an
    /// intent with only an action and a component.
    private func commonPrefix(extendedFlags: Bool) -> Parcel {
        var parcel = Parcel()
        parcel.appendString8("android.intent.action.VIEW")
        parcel.append(Int32(0))  // no Uri
        parcel.appendString8(nil)  // type
        parcel.appendString8(nil)  // identifier
        parcel.append(Int32(0x1000_0000))  // flags
        if extendedFlags { parcel.append(Int32(0)) }
        parcel.appendString8(nil)  // package
        parcel.append("com.example")
        parcel.append("com.example.Main")
        parcel.append(Int32(0))  // no source bounds
        parcel.append(Int32(0))  // no categories
        parcel.append(Int32(0))  // no selector
        parcel.append(Int32(0))  // no ClipData
        parcel.append(Int32(-2))  // content user hint
        parcel.append(Int32(-1))  // no extras
        return parcel
    }

    private let intent = Intent(
        action: "android.intent.action.VIEW", flags: 0x1000_0000,
        component: ComponentName(packageName: "com.example", className: "com.example.Main")
    )

    @Test(arguments: Intent.Layout.allCases)
    func matchesEachReleaseLayout(_ layout: Intent.Layout) throws {
        var expected = commonPrefix(extendedFlags: layout >= .android15)
        if layout >= .android13 { expected.append(Int32(0)) }  // no original intent
        if layout >= .android16 { expected.append(Int32(0)) }  // no creator token

        try Intent.Layout.$scoped.withValue(layout) {
            var parcel = Parcel()
            try intent.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
            var reader = parcel.reader()
            #expect(try Intent(from: &reader) == intent)
            #expect(reader.isAtEnd)
        }
    }

    @Test func layoutsByApiLevel() {
        #expect(Intent.Layout(apiLevel: 29) == nil)
        #expect(Intent.Layout(apiLevel: 30) == .android11)
        #expect(Intent.Layout(apiLevel: 32) == .android11)
        #expect(Intent.Layout(apiLevel: 34) == .android13)
        #expect(Intent.Layout(apiLevel: 35) == .android15)
        #expect(Intent.Layout(apiLevel: 37) == .android16)
        #expect(Intent.layout == .android16)
    }

    @Test func everyFieldRoundTrips() throws {
        let token = BinderStub(descriptor: "android.os.IBinder")
        let full = Intent(
            action: "android.intent.action.SEND",
            data: "content://com.example/items/1",
            type: "text/plain",
            identifier: "id",
            flags: 1,
            extendedFlags: 2,
            package: "com.example",
            component: ComponentName(packageName: "com.example", className: "com.example.Share"),
            sourceBounds: Rect(left: 1, top: 2, right: 3, bottom: 4),
            categories: ["android.intent.category.DEFAULT", "android.intent.category.BROWSABLE"],
            selector: Intent(action: "android.intent.action.MAIN", categories: ["android.intent.category.APP_BROWSER"]),
            contentUserHint: 10,
            extras: Bundle(["android.intent.extra.TEXT": .string("hi")]),
            originalIntent: Intent(action: "original"),
            creatorToken: Intent.CreatorToken(
                token: token, nestedIntentKeys: [Intent.NestedIntentKey(type: 1, key: "android.intent.extra.INTENT", index: 0)]
            )
        )
        var parcel = Parcel()
        try full.write(to: &parcel)
        // The creator token is the only kernel object.
        #expect(parcel.objectOffsets.count == 1)
        var reader = parcel.reader()
        let decoded = try Intent(from: &reader)
        #expect(decoded == full)
        #expect(decoded.creatorToken?.token === token)
        #expect(decoded.selector?.categories == ["android.intent.category.APP_BROWSER"])
        #expect(reader.isAtEnd)
    }

    @Test func olderLayoutsDropNewerFields() throws {
        let intent = Intent(action: "a", extendedFlags: 5, originalIntent: Intent(action: "b"))
        try Intent.Layout.$scoped.withValue(.android11) {
            var parcel = Parcel()
            try intent.write(to: &parcel)
            var reader = parcel.reader()
            #expect(try Intent(from: &reader) == Intent(action: "a"))
            #expect(reader.isAtEnd)
        }
    }

    @Test func rejectsClipData() throws {
        var parcel = Parcel()
        parcel.appendString8("a")
        parcel.append(Int32(0))  // no Uri
        parcel.appendString8(nil)
        parcel.appendString8(nil)
        parcel.append(Int32(0))  // flags
        parcel.append(Int32(0))  // extended flags
        parcel.appendString8(nil)
        parcel.appendNullString()  // no component
        parcel.append(Int32(0))  // no source bounds
        parcel.append(Int32(0))  // no categories
        parcel.append(Int32(0))  // no selector
        parcel.append(Int32(1))  // ClipData, which cannot be read
        var reader = parcel.reader()
        #expect(throws: ParcelError.invalidLength(1)) { try Intent(from: &reader) }
    }
}
