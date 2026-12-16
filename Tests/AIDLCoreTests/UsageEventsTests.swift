@testable import AndroidFramework
import Binder
import Testing

/// `UsageEvents` and `UsageEventsQuery`, as their Java `writeToParcel` writes
/// them.
@Suite struct UsageEventsTests {

    private static let extras = PersistableBundle(["k": .int(1)])

    private static func events(_ release: AndroidRelease) -> [UsageEvents.Event] {
        var foreground = UsageEvents.Event(eventType: 1, timeStamp: 1000, packageName: "com.b", className: "com.b.Main")
        foreground.instanceId = 3
        foreground.taskRootPackageName = "com.b"
        foreground.taskRootClassName = "com.b.Main"
        var shortcut = UsageEvents.Event(eventType: 8, timeStamp: 2000, packageName: "com.a")
        shortcut.shortcutId = "s1"
        var bucket = UsageEvents.Event(eventType: 11, timeStamp: 3000, packageName: "com.a")
        bucket.bucketAndReason = 0x000A_0001
        bucket.flags = 1
        var interaction = UsageEvents.Event(eventType: 7, timeStamp: 4000, packageName: "com.a")
        if release >= .android15 { interaction.extras = extras }
        return [foreground, shortcut, bucket, interaction]
    }

    @Test(arguments: AndroidRelease.allCases.filter { $0 < .android15 })
    func blobMatchesJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            // Package and class names are indices into the sorted pool:
            // com.a = 0, com.b = 1, com.b.Main = 2.
            var list = Parcel()
            for value: Int32 in [1, 2, 3, 1, 2, 1] { list.append(value) }
            list.append(Int64(1000)); list.append(Int32(0))
            for value: Int32 in [0, -1, 0, -1, -1, 8] { list.append(value) }
            list.append(Int64(2000)); list.append("s1"); list.append(Int32(0))
            for value: Int32 in [0, -1, 0, -1, -1, 11] { list.append(value) }
            list.append(Int64(3000)); list.append(Int32(0x000A_0001)); list.append(Int32(1))
            for value: Int32 in [0, -1, 0, -1, -1, 7] { list.append(value) }
            list.append(Int64(4000)); list.append(Int32(0))  // no extras before Android 15

            var blob = Parcel()
            blob.append(Int32(4)); blob.append(Int32(0))
            blob.append(Int32(3)); blob.append("com.a"); blob.append("com.b"); blob.append("com.b.Main")
            blob.append(Int32(list.bytes.count)); blob.append(Int32(0))
            blob.appendRaw(list.bytes)
            var expected = Parcel()
            expected.append(Int32(blob.bytes.count)); expected.append(Int32(0))  // in place
            expected.appendRaw(blob.bytes)

            let events = UsageEvents(Self.events(release))
            var parcel = Parcel()
            try events.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
            var reader = parcel.reader()
            let read = try UsageEvents(from: &reader)
            #expect(read == events)
            #expect(read.isComplete)
            #expect(reader.isAtEnd)
        }
    }

    /// Java resumes at the position written after the length, not by counting
    /// events, so it has to be that of the next event.
    @Test func blobSaysWhereTheNextEventIs() throws {
        try AndroidRelease.$scoped.withValue(.android14) {
            let event = UsageEvents.Event(eventType: 1, timeStamp: 1000, packageName: "a")
            for (nextIndex, expected): (Int32, Int32) in [(0, 0), (1, 36), (2, 72)] {
                var parcel = Parcel()
                try UsageEvents([event, event], nextIndex: nextIndex).write(to: &parcel)
                var reader = parcel.reader()
                var blob = Parcel(bytes: try reader.readBlob()).reader()
                _ = try blob.readInt32()
                #expect(try blob.readInt32() == nextIndex)
                _ = try blob.readStringArray()
                #expect(try blob.readInt32() == 72)
                #expect(try blob.readInt32() == expected)
            }
        }
    }

    @Test(arguments: AndroidRelease.allCases.filter { $0 >= .android15 })
    func listMatchesJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var expected = Parcel()
            expected.append(Int32(4)); expected.append(Int32(0))
            expected.append("android.app.usage.ParcelableUsageEventList")
            expected.append(Int32(4))
            expected.append(Int32(1))
            expected.append("com.b"); expected.append("com.b.Main"); expected.append(Int32(3))
            expected.append("com.b"); expected.append("com.b.Main")
            expected.append(Int32(1)); expected.append(Int64(1000)); expected.append(Int32(0))
            expected.append(Int32(1))
            expected.append("com.a"); expected.appendNullString(); expected.append(Int32(0))
            expected.appendNullString(); expected.appendNullString()
            expected.append(Int32(8)); expected.append(Int64(2000)); expected.append("s1"); expected.append(Int32(0))
            expected.append(Int32(1))
            expected.append("com.a"); expected.appendNullString(); expected.append(Int32(0))
            expected.appendNullString(); expected.appendNullString()
            expected.append(Int32(11)); expected.append(Int64(3000)); expected.append(Int32(0x000A_0001))
            expected.append(Int32(1))
            expected.append(Int32(1))
            expected.append("com.a"); expected.appendNullString(); expected.append(Int32(0))
            expected.appendNullString(); expected.appendNullString()
            expected.append(Int32(7)); expected.append(Int64(4000))
            expected.append(Int32(1)); try Self.extras.write(to: &expected)
            expected.append(Int32(0))

            let events = UsageEvents(Self.events(release))
            var parcel = Parcel()
            try events.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
            var reader = parcel.reader()
            let read = try UsageEvents(from: &reader)
            #expect(read == events)
            #expect(read.isComplete)
            #expect(reader.isAtEnd)
        }
    }

    @Test(arguments: AndroidRelease.allCases)
    func emptyAndOtherEventTypesRoundTrip(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var parcel = Parcel()
            try UsageEvents().write(to: &parcel)
            var reader = parcel.reader()
            #expect(try UsageEvents(from: &reader) == UsageEvents())
            #expect(reader.isAtEnd)

            var configuration = UsageEvents.Event(eventType: 5, timeStamp: 1)
            configuration.configuration = Configuration()
            var chooser = UsageEvents.Event(eventType: 9, timeStamp: 2, packageName: "com.c")
            chooser.action = "android.intent.action.SEND"
            chooser.contentType = "text/plain"
            chooser.contentAnnotations = ["a", nil]
            var notification = UsageEvents.Event(eventType: 12, timeStamp: 3)
            notification.notificationChannelId = "messages"
            var locus = UsageEvents.Event(eventType: 30, timeStamp: 4)
            locus.locusId = "chat:1"
            let events = UsageEvents([configuration, chooser, notification, locus], nextIndex: 1)
            parcel = Parcel()
            try events.write(to: &parcel)
            reader = parcel.reader()
            #expect(try UsageEvents(from: &reader) == events)
            #expect(reader.isAtEnd)
        }
    }

    @Test func configurationChangeNeedsAConfiguration() {
        var parcel = Parcel()
        #expect(throws: UsageEventsError.missingConfiguration) {
            try UsageEvents([UsageEvents.Event(eventType: 5, timeStamp: 1)]).write(to: &parcel)
        }
    }

    @Test func longListsUseTheRetriever() async throws {
        try await AndroidRelease.$scoped.withValue(.android16) {
            // About 1 KB each, so roughly 64 fit inline.
            let events = (0 ..< 200).map {
                UsageEvents.Event(eventType: 1, timeStamp: Int64($0), packageName: String(repeating: "p", count: 500) + "\($0)")
            }
            var parcel = Parcel()
            try UsageEvents(events).write(to: &parcel)
            #expect(parcel.objectOffsets.count == 1)
            #expect(parcel.bytes.count < UsageEvents.maximumInlineSize + 2048)

            var reader = parcel.reader()
            let read = try UsageEvents(from: &reader)
            #expect(!read.isComplete)
            #expect(read.count == 200)
            #expect(read.events.count < 200)
            #expect(try await read.allEvents() == events)
            var copy = Parcel()
            #expect(throws: UsageEventsError.notWritable) { try read.write(to: &copy) }
        }
    }

    @Test func rejectsAnIndexOutsideThePool() throws {
        try AndroidRelease.$scoped.withValue(.android14) {
            var list = Parcel()
            for value: Int32 in [5, -1, 0, -1, -1, 1] { list.append(value) }
            list.append(Int64(0)); list.append(Int32(0))
            var blob = Parcel()
            blob.append(Int32(1)); blob.append(Int32(0))
            blob.append(Int32(1)); blob.append("com.a")
            blob.append(Int32(list.bytes.count)); blob.append(Int32(0))
            blob.appendRaw(list.bytes)
            var parcel = Parcel()
            parcel.append(Int32(blob.bytes.count)); parcel.append(Int32(0))
            parcel.appendRaw(blob.bytes)
            var reader = parcel.reader()
            #expect(throws: UsageEventsError.invalidStringIndex(5)) { try UsageEvents(from: &reader) }
        }
    }

    @Test func queryMatchesJava() throws {
        let query = UsageEventsQuery(
            beginTimeMillis: 1000, endTimeMillis: 2000, eventTypes: [1, 2], userId: 10, packageNames: ["com.a"]
        )
        var expected = Parcel()
        expected.append(Int64(1000)); expected.append(Int64(2000))
        expected.append(Int32(2)); expected.append(Int32(2)); expected.append(Int32(1)); expected.append(Int32(2))
        expected.append(Int32(10))
        expected.append(Int32(1)); expected.append(Int32(1)); expected.append("com.a")
        var parcel = Parcel()
        try query.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try UsageEventsQuery(from: &reader) == query)
        #expect(reader.isAtEnd)
    }

    @Test func queryRejectsMismatchedLengths() {
        var parcel = Parcel()
        parcel.append(Int64(0)); parcel.append(Int64(0))
        parcel.append(Int32(3)); parcel.append(Int32(1)); parcel.append(Int32(1))
        var reader = parcel.reader()
        #expect(throws: ParcelError.self) { try UsageEventsQuery(from: &reader) }
    }
}
