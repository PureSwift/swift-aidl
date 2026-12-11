@testable import AndroidFramework
import Binder
import Testing

/// `ShortcutInfo` and `Person`, as their Java `writeToParcel` writes them.
@Suite struct ShortcutInfoTests {

    private static let person: Person = {
        var person = Person(name: "Ada", key: "ada", uri: "mailto:ada@example.com")
        person.isImportant = true
        return person
    }()

    private static func appendPerson(to p: inout Parcel) {
        p.append(Int32(1)); p.appendString8("Ada")  // CharSequence
        p.append(Int32(0))  // no icon
        p.append("mailto:ada@example.com"); p.append("ada")
        p.append(true); p.append(false)
    }

    @Test func personMatchesJava() throws {
        var expected = Parcel()
        Self.appendPerson(to: &expected)
        var parcel = Parcel()
        try Self.person.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try Person(from: &reader) == Self.person)

        var withIcon = Self.person
        withIcon.icon = Icon(.uri("content://ada"))
        parcel = Parcel()
        try withIcon.write(to: &parcel)
        reader = parcel.reader()
        #expect(try Person(from: &reader) == withIcon)
    }

    private static func shortcut(_ release: AndroidRelease) -> ShortcutInfo {
        var shortcut = ShortcutInfo(userId: 10, id: "chat-ada", packageName: "com.example.chat")
        shortcut.activity = ComponentName(packageName: "com.example.chat", className: ".Main")
        shortcut.flags = 1 << 1
        shortcut.lastChangedTimestamp = 1_700_000_000_000
        shortcut.title = "Ada"
        shortcut.rank = 2
        shortcut.categories = ["b.share", "a.conversation"]
        shortcut.persons = [person]
        shortcut.locusId = LocusId("chat:ada")
        if release >= .android12 { shortcut.startingThemeResName = "Theme.Chat" }
        if release >= .android13 {
            shortcut.excludedSurfaces = 1
            shortcut.capabilityBindings = ["actions.intent.SEND": ["recipient": ["ada", "bob"]]]
        }
        return shortcut
    }

    @Test(arguments: AndroidRelease.allCases)
    func matchesJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var e = Parcel()
            e.append(Int32(10)); e.appendString8("chat-ada"); e.appendString8("com.example.chat")
            e.append("android.content.ComponentName")
            try ComponentName(packageName: "com.example.chat", className: ".Main").write(to: &e)
            e.append(Int32(2)); e.append(Int32(0)); e.append(Int64(1_700_000_000_000)); e.append(Int32(0))
            e.append(Int32(1))  // all fields follow
            e.appendNullString()  // no icon
            e.append(Int32(1)); e.appendString8("Ada"); e.append(Int32(0))  // title
            e.append(Int32(1)); e.appendString8(nil); e.append(Int32(0))  // text
            e.append(Int32(1)); e.appendString8(nil); e.append(Int32(0))  // disabled message
            e.append(Int32(-1)); e.append(Int32(-1))  // intents, their extras
            e.append(Int32(2)); e.appendNullString()  // rank, extras
            for _ in 0 ..< 5 { e.appendString8(nil) }  // bitmap path, resource names
            e.append(Int32(2)); e.appendString8("a.conversation"); e.appendString8("b.share")
            e.append(Int32(1)); e.append("android.app.Person"); Self.appendPerson(to: &e)
            e.append("android.content.LocusId"); try LocusId("chat:ada").write(to: &e)
            e.appendString8(nil)  // icon URI
            if release >= .android12 { e.appendString8("Theme.Chat") }
            if release >= .android13 {
                e.append(Int32(1))
                // One capability: VAL_STRING key, then a length-prefixed VAL_MAP.
                e.append(Int32(1)); e.append(Int32(0)); e.append("actions.intent.SEND")
                var list = Parcel()
                list.append(Int32(2))
                list.append(Int32(0)); list.append("ada")
                list.append(Int32(0)); list.append("bob")
                var map = Parcel()
                map.append(Int32(1))
                map.append(Int32(0)); map.append("recipient")
                map.append(Int32(11)); map.append(Int32(list.bytes.count)); map.appendRaw(list.bytes)
                e.append(Int32(2)); e.append(Int32(map.bytes.count)); e.appendRaw(map.bytes)
            }

            let shortcut = Self.shortcut(release)
            var parcel = Parcel()
            try shortcut.write(to: &parcel)
            #expect(parcel.bytes == e.bytes)
            var reader = parcel.reader()
            #expect(try ShortcutInfo(from: &reader) == shortcut)
            #expect(reader.isAtEnd)
        }
    }

    @Test(arguments: AndroidRelease.allCases)
    func keyFieldsOnly(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var shortcut = ShortcutInfo(userId: 0, id: "s", packageName: nil)
            shortcut.flags = ShortcutInfo.keyFieldsOnlyFlag
            shortcut.title = "dropped"
            var e = Parcel()
            e.append(Int32(0)); e.appendString8("s"); e.appendString8(nil); e.appendNullString()
            e.append(ShortcutInfo.keyFieldsOnlyFlag); e.append(Int32(0)); e.append(Int64(0)); e.append(Int32(0))
            e.append(Int32(0))
            var parcel = Parcel()
            try shortcut.write(to: &parcel)
            #expect(parcel.bytes == e.bytes)
            var reader = parcel.reader()
            shortcut.title = nil
            #expect(try ShortcutInfo(from: &reader) == shortcut)
        }
    }

    @Test func emptyCapabilityBindingsAreNull() throws {
        try AndroidRelease.$scoped.withValue(.android16) {
            let shortcut = ShortcutInfo(userId: 0, id: "s", packageName: nil)
            var parcel = Parcel()
            try shortcut.write(to: &parcel)
            #expect(Array(parcel.bytes.suffix(4)) == [0xFF, 0xFF, 0xFF, 0xFF])
        }
    }
}
