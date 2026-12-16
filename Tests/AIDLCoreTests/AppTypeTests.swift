@testable import AndroidFramework
import Binder
import Testing

/// The `android.app` types for process starts, noted operations, game modes
/// and notification history, against field lists taken from each release's
/// Java `writeToParcel`.
@Suite struct AppTypeTests {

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

    private static func strings(_ values: String?..., to parcel: inout Parcel) {
        for value in values { if let value { parcel.append(value) } else { parcel.appendNullString() } }
    }

    /// `writeBlob`, in place.
    private static func blob(_ contents: Parcel, to parcel: inout Parcel) {
        ints(Int32(contents.bytes.count), 0, to: &parcel)
        parcel.appendRaw(contents.bytes)
    }

    @Test func applicationStartInfo() throws {
        var info = ApplicationStartInfo()
        info.startupState = 2
        info.pid = 100
        info.realUid = 99001
        info.packageUid = 10001
        info.definingUid = 10002
        info.packageName = "com.example"
        info.processName = "com.example:remote"
        info.reason = 6
        info.startupTimestamps = [4: 1 << 40, 0: 5, 1: 6]
        info.startType = 1
        info.intent = Intent(action: "android.intent.action.MAIN")
        info.launchMode = 3
        info.wasForceStopped = true
        info.monotonicCreationTime = 1 << 33
        info.startComponent = 1
        try Self.check(info, from: .android14) { p, release in
            Self.ints(2, 100, 99001, 10001, 10002, to: &p)
            if release >= .android15 { Self.strings("com.example", to: &p) }
            Self.strings("com.example:remote", to: &p)
            Self.ints(6, 3, to: &p)
            for (step, time): (Int32, Int64) in [(0, 5), (1, 6), (4, 1 << 40)] {
                Self.ints(step, to: &p)
                Self.longs(time, to: &p)
            }
            Self.ints(1, to: &p)
            Self.strings("android.content.Intent", to: &p)
            try Intent(action: "android.intent.action.MAIN").write(to: &p)
            Self.ints(3, to: &p)
            if release >= .android15 { Self.ints(1, to: &p) }
            if release >= .android16 {
                Self.longs(1 << 33, to: &p)
                Self.ints(1, to: &p)
            }
        }
        try Self.check(ApplicationStartInfo(), from: .android14) { p, release in
            Self.ints(0, 0, 0, 0, 0, to: &p)
            if release >= .android15 { Self.strings(nil, to: &p) }
            Self.strings(nil, to: &p)
            Self.ints(0, 0, 0, to: &p)
            Self.strings(nil, to: &p)
            Self.ints(0, to: &p)
            if release >= .android15 { Self.ints(0, to: &p) }
            if release >= .android16 { Self.ints(0, 0, 0, to: &p) }
        }
    }

    @Test func asyncNotedAppOp() throws {
        let op = AsyncNotedAppOp(opCode: 1, notingUid: 1000, attributionTag: "tag", message: "why", time: 1 << 40)
        try Self.check(op, from: .android11) { p, _ in
            Self.ints(4, 1, 1000, to: &p)
            Self.strings("tag", "why", to: &p)
            Self.longs(1 << 40, to: &p)
        }
        try Self.check(AsyncNotedAppOp(opCode: 1, notingUid: 1000, message: "why", time: 2), from: .android11) { p, _ in
            Self.ints(0, 1, 1000, to: &p)
            Self.strings("why", to: &p)
            Self.longs(2, to: &p)
        }
    }

    @Test func gameModes() throws {
        let configuration = GameModeConfiguration(scalingFactor: 0.5, fpsOverride: 60)
        try Self.check(configuration, from: .android14) { p, _ in
            p.append(bitPattern: Float(0.5).bitPattern)
            Self.ints(60, to: &p)
        }
        let info = GameModeInfo(
            activeGameMode: 2, availableGameModes: [1, 2, 4], overriddenGameModes: [3], isDownscalingAllowed: true,
            isFpsOverrideAllowed: false,
            configurations: [4: GameModeConfiguration(scalingFactor: 1), 2: configuration])
        try Self.check(info, from: .android13) { p, release in
            Self.ints(2, to: &p)
            // Android 13 writes the number of modes twice.
            if release < .android14 { Self.ints(3, to: &p) }
            Self.ints(3, 1, 2, 4, to: &p)
            guard release >= .android14 else { return }
            Self.ints(1, 3, 1, 0, to: &p)
            Self.ints(2, to: &p)
            for (mode, scale, rate): (Int32, Float, Int32) in [(2, 0.5, 60), (4, 1, 0)] {
                var value = Parcel()
                Self.strings("android.app.GameModeConfiguration", to: &value)
                value.append(bitPattern: scale.bitPattern)
                Self.ints(rate, to: &value)
                Self.ints(1, mode, 4, Int32(value.bytes.count), to: &p)
                p.appendRaw(value.bytes)
            }
        }
    }

    @Test func gameModeConfigurationsOfAnotherType() throws {
        var parcel = Parcel()
        Self.ints(1, 0, 0, 1, 1, 1, to: &parcel)
        try Bundle.Value.int(2).write(to: &parcel)
        try Bundle.Value.string("fast").write(to: &parcel)
        try AndroidRelease.$scoped.withValue(.android16) { () throws in
            var reader = parcel.reader()
            #expect(throws: GameModeInfoError.unexpectedConfiguration) { try GameModeInfo(from: &reader) }
        }
    }

    @Test func remoteLockscreenValidationSession() throws {
        let session = RemoteLockscreenValidationSession(lockType: 1, sourcePublicKey: [1, 2, 3, 4, 5], remainingAttempts: 4)
        try Self.check(session, from: .android14) { p, _ in
            Self.ints(1, 5, 0x0403_0201, 5, 4, to: &p)
        }
    }

    @Test func vr2dDisplayProperties() throws {
        let properties = Vr2dDisplayProperties(width: 1400, height: 1800, dpi: 320, addedFlags: 1, removedFlags: 2)
        try Self.check(properties, from: .android11) { p, _ in
            Self.ints(1400, 1800, 320, 1, 2, to: &p)
        }
    }

    // MARK: - Notification history

    private static let icon = Icon(.resource(packageName: "com.a", id: 3))

    private static func history(nextIndex: Int32 = 0, icon: Icon?) -> NotificationHistory {
        NotificationHistory([
            .init(
                packageName: "com.b", channelName: "News", channelId: "news", conversationId: "chat", uid: 10002,
                userId: 0, postedTime: 1 << 40, title: "Hi", text: "There", icon: icon),
            .init(
                packageName: "com.a", channelName: nil, channelId: "news", uid: 10001, userId: 10, postedTime: 7,
                title: nil, text: "Odd", icon: icon),
        ], nextIndex: nextIndex)
    }

    /// The second notification's offset is where reading resumes after one.
    private static func list(_ release: AndroidRelease) throws -> (Parcel, second: Int) {
        // The pool sorts by code unit: News, chat, com.a, com.b, news.
        var list = Parcel()
        func end() throws {
            if release < .android13 { try icon.write(to: &list) } else { ints(0, to: &list) }
        }
        ints(3, 0, 4, 1, 10002, 0, to: &list)
        longs(1 << 40, to: &list)
        strings("Hi", "There", to: &list)
        try end()
        let second = list.bytes.count
        ints(2, -1, 4, -1, 10001, 10, to: &list)
        longs(7, to: &list)
        strings(nil, "Odd", to: &list)
        try end()
        return (list, second)
    }

    @Test(arguments: AndroidRelease.allCases, [Int32(0), 1])
    func notificationHistory(release: AndroidRelease, nextIndex: Int32) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in
            let (list, second) = try Self.list(release)
            var contents = Parcel()
            Self.ints(2, nextIndex, 5, to: &contents)
            Self.strings("News", "chat", "com.a", "com.b", "news", to: &contents)
            Self.ints(Int32(list.bytes.count), nextIndex == 0 ? 0 : Int32(second), to: &contents)
            contents.appendRaw(list.bytes)
            var expected = Parcel(), parcel = Parcel()
            Self.blob(contents, to: &expected)
            try Self.history(nextIndex: nextIndex, icon: Self.icon).write(to: &parcel)
            #expect(parcel == expected)
            var reader = expected.reader()
            let read = try NotificationHistory(from: &reader)
            #expect(reader.isAtEnd)
            #expect(read == Self.history(nextIndex: nextIndex, icon: release < .android13 ? Self.icon : nil))
        }
    }

    @Test func emptyNotificationHistory() throws {
        try Self.check(NotificationHistory(), from: .android11) { p, _ in
            var contents = Parcel()
            Self.ints(0, 0, to: &contents)
            Self.blob(contents, to: &p)
        }
    }

    @Test func notificationHistoryReadsAnIcon() throws {
        try AndroidRelease.$scoped.withValue(.android16) { () throws in
            var list = Parcel()
            Self.ints(-1, -1, -1, -1, 1, 2, to: &list)
            Self.longs(3, to: &list)
            Self.strings(nil, nil, to: &list)
            Self.ints(1, to: &list)
            try Self.icon.write(to: &list)
            var contents = Parcel(), parcel = Parcel()
            Self.ints(1, 0, 0, Int32(list.bytes.count), 0, to: &contents)
            contents.appendRaw(list.bytes)
            Self.blob(contents, to: &parcel)
            var reader = parcel.reader()
            #expect(try NotificationHistory(from: &reader).notifications.first?.icon == Self.icon)
        }
    }

    @Test func notificationHistoryErrors() throws {
        AndroidRelease.$scoped.withValue(.android12) {
            var parcel = Parcel()
            #expect(throws: NotificationHistoryError.missingIcon) { try Self.history(icon: nil).write(to: &parcel) }
        }
        var contents = Parcel(), parcel = Parcel()
        Self.ints(1, 0, 0, 4, 0, 9, to: &contents)
        Self.blob(contents, to: &parcel)
        var reader = parcel.reader()
        #expect(throws: NotificationHistoryError.invalidStringIndex(9)) { try NotificationHistory(from: &reader) }
    }
}
