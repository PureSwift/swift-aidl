@testable import AndroidFramework
import Binder
import Testing

/// `NotificationChannelGroup`, as its Java `writeToParcel` writes it, and
/// ``ParceledListSlice`` read in place.
@Suite struct NotificationChannelGroupTests {

    private static func channel(_ id: String) -> NotificationChannel {
        NotificationChannel(id: id, name: id.capitalized, importance: 3)
    }

    @Test(arguments: AndroidRelease.allCases)
    func matchesJava(release: AndroidRelease) throws {
        let channels = [Self.channel("inbox"), Self.channel("sent")]
        let group = NotificationChannelGroup(
            id: "work", name: "Work", description: "Work account", channels: channels, userLockedFields: 1
        )
        try AndroidRelease.$scoped.withValue(release) {
            var expected = Parcel()
            expected.append(Int32(1)); expected.append("work")
            if release >= .android14 {
                expected.append(Int32(1)); expected.append("Work")
                expected.append(Int32(1)); expected.append("Work account")
                expected.append(Int32(1))  // channels present
                expected.append("android.content.pm.ParceledListSlice")
                expected.append(Int32(2)); expected.append("android.app.NotificationChannel")
                for channel in channels {
                    expected.append(Int32(1))
                    try channel.write(to: &expected)
                }
            } else {
                expected.append(Int32(1)); expected.appendString8("Work")  // CharSequence
                expected.append(Int32(1)); expected.append("Work account")
                expected.append(Int32(2))
                for channel in channels {
                    expected.append("android.app.NotificationChannel")
                    try channel.write(to: &expected)
                }
            }
            expected.append(false)  // blocked
            expected.append(Int32(1))  // user-locked fields

            var parcel = Parcel()
            try group.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)

            var reader = parcel.reader()
            let read = try NotificationChannelGroup(from: &reader)
            #expect(read == group && !read.hasMoreChannels)
            #expect(reader.isAtEnd)
        }
    }

    @Test func missingNameReadsAsEmptyFromAndroid14() throws {
        var parcel = Parcel()
        parcel.append(Int32(0)); parcel.append(Int32(0)); parcel.append(Int32(0))  // id, name, description
        parcel.append(Int32(0))  // no channels
        parcel.append(true); parcel.append(Int32(0))
        try AndroidRelease.$scoped.withValue(.android14) {
            var reader = parcel.reader()
            let group = try NotificationChannelGroup(from: &reader)
            #expect(group.name == "" && group.channels.isEmpty && group.isBlocked)
            #expect(reader.isAtEnd)
        }
    }

    /// Channels past 64 KB stay with the sender, and the fields after the
    /// slice are still read.
    @Test func fetchesChannelsThatDidNotFit() async throws {
        let channels = (0 ..< 200).map { index in
            var channel = Self.channel("channel\(index)")
            channel.description = String(repeating: "d", count: 1000)
            return channel
        }
        let group = NotificationChannelGroup(id: "big", name: "Big", channels: channels, isBlocked: true, userLockedFields: 7)
        var parcel = Parcel()
        try group.write(to: &parcel)

        var reader = parcel.reader()
        let read = try NotificationChannelGroup(from: &reader)
        #expect(reader.isAtEnd)
        #expect(read.hasMoreChannels)
        #expect(!read.channels.isEmpty && read.channels.count < channels.count)
        #expect(read.channels == Array(channels.prefix(read.channels.count)))
        #expect(read.isBlocked && read.userLockedFields == 7)
        #expect(try await read.allChannels() == channels)
    }

    @Test func inPlaceSliceRejectsAnotherClass() throws {
        var parcel = Parcel()
        try ParceledListSlice([Rect(left: 1)]).write(to: &parcel)
        var reader = parcel.reader()
        #expect(throws: ParceledListSliceError.wrongElementType(expected: "android.app.NotificationChannel", actual: "android.graphics.Rect")) {
            try ParceledListSlice(from: &reader, elementType: NotificationChannel.self)
        }
    }

    @Test func completeInPlaceSliceCanBeWrittenAgain() throws {
        var parcel = Parcel()
        try ParceledListSlice([Rect(left: 1), Rect(top: 2)]).write(to: &parcel)
        var reader = parcel.reader()
        let slice = try ParceledListSlice(from: &reader, elementType: Rect.self)
        #expect(slice.isComplete && reader.isAtEnd)
        #expect(try slice.inlineElements(as: Rect.self) == [Rect(left: 1), Rect(top: 2)])
        var again = Parcel()
        try slice.write(to: &again)
        #expect(again.bytes == parcel.bytes)
    }
}
