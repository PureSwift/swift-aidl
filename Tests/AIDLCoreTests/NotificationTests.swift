@testable import AndroidFramework
import Binder
import Foundation
import SystemPackage
import Testing

// Foundation has both names too.
private typealias Notification = AndroidFramework.Notification
private typealias Bundle = AndroidFramework.Bundle

/// `Notification` and the types around it, as their Java `writeToParcel`
/// lays them out.
@Suite struct NotificationTests {

    private let first = PendingIntent(target: BinderStub(descriptor: "first"))
    private let second = PendingIntent(target: BinderStub(descriptor: "second"))
    private let icon = Icon(.resource(packageName: "com.example", id: 7))

    private func check<T: BinderParcelable & Equatable>(
        _ value: T, on releases: [AndroidRelease] = AndroidRelease.allCases,
        expected: (inout Parcel, AndroidRelease) throws -> Void
    ) throws {
        for release in releases {
            try AndroidRelease.$scoped.withValue(release) {
                var parcel = Parcel(), other = Parcel()
                try value.write(to: &parcel)
                try expected(&other, release)
                #expect(parcel == other, "\(release)")
                var reader = parcel.reader()
                #expect(try T(from: &reader) == value, "\(release)")
                #expect(reader.isAtEnd)
            }
        }
    }

    /// `writeValue` of a `PendingIntent`.
    private func appendValue(_ intent: PendingIntent, to parcel: inout Parcel, _ release: AndroidRelease) {
        let name = "android.app.PendingIntent"
        parcel.append(Int32(4))
        if release >= .android13 {
            var contents = Parcel()
            contents.append(name); contents.appendStrongBinder(intent.target)
            parcel.append(Int32(contents.bytes.count))
        }
        parcel.append(name)
        parcel.appendStrongBinder(intent.target)
    }

    @Test func remoteInputMatchesJava() throws {
        var input = RemoteInput(resultKey: "reply", label: "Reply", choices: ["Yes", "No"])
        input.editChoicesBeforeSending = 2
        input.allowedDataTypes = ["image/png"]
        try check(input) { parcel, _ in
            parcel.append("reply")
            parcel.append(Int32(1)); parcel.appendString8("Reply")
            parcel.append(Int32(2))
            for choice in ["Yes", "No"] { parcel.append(Int32(1)); parcel.appendString8(choice) }
            parcel.append(Int32(1)); parcel.append(Int32(2))
            parcel.append(Int32(0))  // empty extras
            parcel.append(Int32(1)); parcel.append(Int32(0)); parcel.append("image/png")
        }
    }

    @Test func actionMatchesJava() throws {
        var action = Notification.Action(icon: icon, title: "Reply", intent: first)
        action.remoteInputs = [RemoteInput(resultKey: "r")]
        action.semanticAction = 1
        action.isContextual = true
        func expect(_ parcel: inout Parcel, _ release: AndroidRelease) throws {
            parcel.append(Int32(1)); try icon.write(to: &parcel)
            parcel.append(Int32(1)); parcel.appendString8("Reply")
            parcel.append(Int32(1)); parcel.appendStrongBinder(first.target)
            parcel.append(Int32(0))
            parcel.append(Int32(1)); parcel.append(Int32(1)); try RemoteInput(resultKey: "r").write(to: &parcel)
            for value: Int32 in [1, 1, 1] { parcel.append(value) }
        }
        try check(action, on: [.android11]) { try expect(&$0, $1) }
        action.isAuthenticationRequired = true
        try check(action, on: AndroidRelease.allCases.filter { $0 >= .android12 }) {
            try expect(&$0, $1)
            $0.append(Int32(1))
        }
    }

    @Test func bubbleMetadataMatchesJava() throws {
        var bubble = Notification.BubbleMetadata()
        bubble.intent = first
        bubble.desiredHeight = 300
        bubble.flags = 1
        bubble.deleteIntent = second
        bubble.shortcutId = "chat"
        try check(bubble) { parcel, _ in
            parcel.append(Int32(1)); parcel.appendStrongBinder(first.target)
            parcel.append(Int32(0))
            parcel.append(Int32(300)); parcel.append(Int32(1))
            parcel.append(Int32(1)); parcel.appendStrongBinder(second.target)
            parcel.append(Int32(0))
            parcel.append(Int32(1)); parcel.appendString8("chat")
        }
        bubble.shortcutId = ""
        var parcel = Parcel()
        try bubble.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try Notification.BubbleMetadata(from: &reader).shortcutId == nil)
    }

    private func notification(_ release: AndroidRelease) -> Notification {
        var notification = Notification(channelId: "chat", smallIcon: icon)
        notification.allowlistToken = BinderToken(first.target)
        notification.when = 1000
        notification.creationTime = 2000
        notification.number = 3
        notification.contentIntent = first
        notification.tickerText = "ticker"
        notification.flags = 0x210
        notification.sound = "content://sound"
        notification.audioAttributes = AudioAttributes(usage: 5)
        notification.vibrate = [0, 100]
        notification.category = "msg"
        notification.groupKey = "group"
        notification.extras = Bundle(["android.title": .string("Hi")])
        notification.actions = [Notification.Action(title: "Reply", intent: second)]
        notification.visibility = 1
        var publicVersion = Notification(channelId: "chat")
        publicVersion.number = 9
        notification.publicVersion = publicVersion
        notification.color = -1
        notification.timeoutAfter = 5000
        notification.shortcutId = "s"
        notification.locusId = LocusId("l")
        notification.settingsText = "settings"
        notification.groupAlertBehavior = 2
        notification.allowSystemGeneratedContextualActions = false
        if release >= .android12 { notification.foregroundServiceBehavior = 1 }
        notification.allPendingIntents = [first, second]
        return notification
    }

    @Test(arguments: AndroidRelease.allCases)
    func notificationMatchesJava(release: AndroidRelease) throws {
        let notification = notification(release)
        try check(notification, on: [release]) { parcel, release in
            parcel.append(Int32(1))
            parcel.appendStrongBinder(first.target)
            parcel.append(Int64(1000)); parcel.append(Int64(2000))
            parcel.append(Int32(1)); try icon.write(to: &parcel)
            parcel.append(Int32(3))
            parcel.append(Int32(1)); parcel.appendStrongBinder(first.target)
            parcel.append(Int32(0))  // delete intent
            parcel.append(Int32(1)); parcel.append(Int32(1)); parcel.appendString8("ticker")
            for _ in 0 ..< 3 { parcel.append(Int32(0)) }  // ticker view, content view, large icon
            parcel.append(Int32(0)); parcel.append(Int32(0x210))
            parcel.append(Int32(1)); try Uri("content://sound").write(to: &parcel)
            parcel.append(Int32(-1))
            parcel.append(Int32(1)); try AudioAttributes(usage: 5).write(to: &parcel)
            parcel.append(Int32(2)); parcel.append(Int64(0)); parcel.append(Int64(100))
            for _ in 0 ..< 5 { parcel.append(Int32(0)) }  // LED, icon level, full screen intent
            parcel.append(Int32(0))  // priority
            parcel.appendString8("msg"); parcel.appendString8("group"); parcel.appendString8(nil)
            try Bundle(["android.title": .string("Hi")]).write(to: &parcel)
            parcel.append(Int32(1)); parcel.append(Int32(1))
            try Notification.Action(title: "Reply", intent: second).write(to: &parcel)
            for _ in 0 ..< 2 { parcel.append(Int32(0)) }  // big and heads-up views
            parcel.append(Int32(1))  // visibility
            parcel.append(Int32(1)); try notification.publicVersion!.write(to: &parcel)
            parcel.append(Int32(-1))
            parcel.append(Int32(1)); parcel.appendString8("chat")
            parcel.append(Int64(5000))
            parcel.append(Int32(1)); parcel.appendString8("s")
            parcel.append(Int32(1)); try LocusId("l").write(to: &parcel)
            parcel.append(Int32(0))  // badge icon
            parcel.append(Int32(1)); parcel.append(Int32(1)); parcel.appendString8("settings")
            parcel.append(Int32(2))
            parcel.append(Int32(0)); parcel.append(Int32(0))  // no bubble, no contextual actions
            if release >= .android12 { parcel.append(Int32(1)) }
            parcel.append(Int32(2))
            appendValue(first, to: &parcel, release)
            appendValue(second, to: &parcel, release)
        }
    }

    @Test func collectsIntents() throws {
        var notification = Notification()
        notification.contentIntent = first
        notification.actions = [
            Notification.Action(title: "a", intent: first), Notification.Action(title: "b", intent: nil),
        ]
        notification.bubbleMetadata = Notification.BubbleMetadata()
        notification.bubbleMetadata?.deleteIntent = second
        var parcel = Parcel()
        try notification.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try Notification(from: &reader).allPendingIntents == [first, second])

        var empty = Parcel()
        try Notification().write(to: &empty)
        var emptyReader = empty.reader()
        #expect(try Notification(from: &emptyReader).allPendingIntents == nil)
    }

    /// Text with a span Java does not have cannot be decoded, but the bundle's
    /// length lets the rest of the notification be read.
    @Test(arguments: AndroidRelease.allCases)
    func keepsUndecodedExtras(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var entries = Parcel()
            entries.append(Int32(1)); entries.append("android.title")
            entries.append(Int32(10)); entries.append(Int32(0)); entries.appendString8("styled"); entries.append(Int32(99))
            var notification = Notification(channelId: "chat")
            notification.extras = nil
            notification.undecodedExtras = entries.bytes
            var parcel = Parcel()
            try notification.write(to: &parcel)
            var reader = parcel.reader()
            let read = try Notification(from: &reader)
            #expect(reader.isAtEnd)
            #expect(read == notification)
            #expect(read.channelId == "chat")
        }
    }

    /// Java's builder puts the app's `ApplicationInfo` in the extras of every
    /// notification.
    @Test(arguments: AndroidRelease.allCases)
    func extrasHoldApplications(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var notification = Notification(channelId: "chat")
            let application = ApplicationInfo()
            notification.extras = Bundle(["android.appInfo": try Bundle.Value(parcelable: application)])
            var parcel = Parcel()
            try notification.write(to: &parcel)
            var reader = parcel.reader()
            let read = try Notification(from: &reader)
            #expect(read.undecodedExtras == nil)
            #expect(try read.extras?["android.appInfo"]?.parcelable(as: ApplicationInfo.self) == application)
        }
    }

    @Test(arguments: AndroidRelease.allCases)
    func customLayoutsMatchJava(release: AndroidRelease) throws {
        var application = ApplicationInfo()
        application.item.packageName = "com.example"
        func views(_ layoutId: Int32, _ intent: PendingIntent) -> RemoteViews {
            let action = RemoteViews.Action.setOnClickResponse(viewId: 1, RemoteViews.Response(pendingIntent: intent))
            return RemoteViews(application: application, layoutId: layoutId, actions: [action])
        }
        var notification = Notification()
        notification.contentView = views(1, second)
        notification.bigContentView = views(2, first)
        notification.headsUpContentView = views(3, second)
        notification.allPendingIntents = [second, first]
        try check(notification, on: [release]) { parcel, release in
            parcel.append(Int32(1))
            parcel.appendStrongBinder(nil)
            parcel.append(Int64(0)); parcel.append(Int64(0))
            for _ in 0 ..< 5 { parcel.append(Int32(0)) }  // icon, number, two intents, ticker text
            parcel.append(Int32(0))  // ticker view
            parcel.append(Int32(1)); try views(1, second).write(to: &parcel)
            for value: Int32 in [0, 0, 0, 0, -1, 0, -1] { parcel.append(value) }  // large icon to vibrate
            for _ in 0 ..< 6 { parcel.append(Int32(0)) }  // LED, icon level, full screen intent, priority
            for _ in 0 ..< 3 { parcel.appendString8(nil) }
            parcel.append(Int32(0)); parcel.append(Int32(-1))  // empty extras, no actions
            parcel.append(Int32(1)); try views(2, first).write(to: &parcel)
            parcel.append(Int32(1)); try views(3, second).write(to: &parcel)
            for _ in 0 ..< 4 { parcel.append(Int32(0)) }  // visibility, public version, color, channel
            parcel.append(Int64(0))
            for value: Int32 in [0, 0, 0, 0, 0, 0, 1] { parcel.append(value) }  // shortcut to contextual actions
            if release >= .android12 { parcel.append(Int32(0)) }
            parcel.append(Int32(2))
            appendValue(second, to: &parcel, release)
            appendValue(first, to: &parcel, release)
        }
        // Found in the layouts when not listed.
        try AndroidRelease.$scoped.withValue(release) {
            var unlisted = notification
            unlisted.allPendingIntents = nil
            var parcel = Parcel(), other = Parcel()
            try unlisted.write(to: &parcel)
            try notification.write(to: &other)
            #expect(parcel == other)
        }
    }

    @Test func statusBarNotificationMatchesJava() throws {
        var summary = Notification(channelId: "c")
        let posted = StatusBarNotification(
            packageName: "com.example", id: 4, tag: "t", uid: 10_001, initialPid: 12, notification: summary,
            user: UserHandle(identifier: 10), postTime: 77, overrideGroupKey: "o", instanceId: InstanceId(id: 6)
        )
        try check(posted) { parcel, _ in
            parcel.append("com.example"); parcel.append("com.example")
            parcel.append(Int32(4))
            parcel.append(Int32(1)); parcel.append("t")
            parcel.append(Int32(10_001)); parcel.append(Int32(12))
            try summary.write(to: &parcel)
            parcel.append(Int32(10)); parcel.append(Int64(77))
            parcel.append(Int32(1)); parcel.append("o")
            parcel.append(Int32(1)); parcel.append(Int32(6))
        }
        #expect(posted.key == "10|com.example|4|t|10001")
        summary.groupKey = "g"
        summary.flags = 0x200
        var grouped = posted
        grouped.notification = summary
        grouped.tag = nil
        #expect(grouped.key == "10|com.example|4|null|10001|o")
    }

    @Test func notificationStatsMatchJava() throws {
        var stats = NotificationStats()
        stats.isSeen = true
        stats.isSnoozed = true
        stats.dismissalSurface = 3
        stats.dismissalSentiment = 1
        try check(stats, on: AndroidRelease.allCases.filter { $0 < .android16 }) { parcel, _ in
            for value: Int32 in [1, 0, 0, 1, 0, 0, 3, 1] { parcel.append(value) }
        }
        stats.hasSmartReplied = true
        try check(stats, on: [.android16]) { parcel, _ in
            for value: Int32 in [1, 0, 0, 1, 1, 0, 0, 3, 1] { parcel.append(value) }
        }
    }

    // MARK: Rankings

    private func ranking(_ release: AndroidRelease) -> NotificationListenerService.Ranking {
        var ranking = NotificationListenerService.Ranking()
        ranking.key = "k"
        ranking.rank = 2
        ranking.importance = 3
        ranking.importanceExplanation = "why"
        ranking.channel = NotificationChannel(id: "c", name: "Chat", importance: 3)
        ranking.overridePeople = ["p"]
        ranking.snoozeCriteria = [SnoozeCriterion(id: "s", explanation: "e", confirmation: nil)]
        ranking.lastAudiblyAlerted = 55
        ranking.smartReplies = ["ok"]
        ranking.isConversation = true
        if release >= .android12 { ranking.rankingScore = 0.5; ranking.rankingAdjustment = 1 }
        if release >= .android14 { ranking.proposedImportance = 4; ranking.hasSensitiveContent = true }
        if release >= .android16 { ranking.summarization = "sum" }
        return ranking
    }

    @Test(arguments: AndroidRelease.allCases)
    func rankingMatchesJava(release: AndroidRelease) throws {
        try check(ranking(release), on: [release]) { parcel, release in
            parcel.append(Int32(2))  // version
            parcel.append("k"); parcel.append(Int32(2))
            parcel.append(Int32(0)); parcel.append(Int32(0))
            parcel.append(Int32(-1000)); parcel.append(Int32(0)); parcel.append(Int32(3))
            parcel.append(Int32(1)); parcel.appendString8("why")
            if release >= .android12 { parcel.appendFloat(0.5) }
            parcel.appendNullString()
            parcel.append("android.app.NotificationChannel")
            try NotificationChannel(id: "c", name: "Chat", importance: 3).write(to: &parcel)
            parcel.append(Int32(1)); parcel.append("p")
            parcel.append(Int32(1)); parcel.append(Int32(1))  // a snooze criterion
            parcel.append(Int32(1)); parcel.append("s")
            parcel.append(Int32(1)); parcel.append(Int32(1)); parcel.appendString8("e")
            parcel.append(Int32(0))
            for _ in 0 ..< 3 { parcel.append(Int32(0)) }  // badge, sentiment, suspended
            parcel.append(Int64(55)); parcel.append(Int32(0))
            parcel.append(Int32(-1))  // no smart actions
            parcel.append(Int32(1)); parcel.append(Int32(1)); parcel.appendString8("ok")
            parcel.append(Int32(0)); parcel.append(Int32(0)); parcel.append(Int32(1))
            parcel.appendNullString()  // no shortcut
            if release >= .android12 { parcel.append(Int32(1)) }
            parcel.append(Int32(0))
            if release >= .android14 { parcel.append(Int32(4)); parcel.append(Int32(1)) }
            if release >= .android16 { parcel.append("sum") }
        }
    }

    private func appendRankingMap(_ rankings: [NotificationListenerService.Ranking], to parcel: inout Parcel) throws {
        parcel.append("android.service.notification.NotificationListenerService$RankingMap")
        parcel.append(Int32(rankings.count))
        for ranking in rankings { try ranking.write(to: &parcel) }
    }

    @Test func rankingUpdateMatchesJava() throws {
        for release in AndroidRelease.allCases where release < .android15 {
            let rankings = [ranking(release), ranking(release)]
            try check(NotificationRankingUpdate(rankings), on: [release]) { parcel, _ in
                try appendRankingMap(rankings, to: &parcel)
            }
        }
        for release: AndroidRelease in [.android15, .android16] {
            AndroidRelease.$scoped.withValue(release) {
                var parcel = Parcel()
                #expect(throws: NotificationRankingUpdateError.sharedMemoryUnsupported) {
                    try NotificationRankingUpdate().write(to: &parcel)
                }
            }
        }
    }

    @Test(arguments: [AndroidRelease.android15, .android16])
    func readsRankingsInSharedMemory(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var other = ranking(release)
            other.key = "other"
            var map = Parcel()
            try appendRankingMap([ranking(release), other], to: &map)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try Data(map.bytes).write(to: url)
            defer { try? FileManager.default.removeItem(at: url) }
            let file = try FileDescriptor.open(FilePath(url.path), .readOnly)

            let action = Notification.Action(title: "Open", intent: first)
            var item = Parcel()
            item.append("android.app.Notification$Action"); try action.write(to: &item)
            let listLength = 4 + 8 + item.bytes.count
            var key = Parcel()
            key.append("other")

            var parcel = Parcel()
            parcel.append("android.os.SharedMemory"); parcel.append(fileDescriptor: file)
            parcel.append(Int32(4 + key.bytes.count + 8 + listLength))
            parcel.append(Int32(0x4C44_4E42))
            parcel.append(Int32(1)); parcel.append("other")
            parcel.append(Int32(11)); parcel.append(Int32(listLength))
            parcel.append(Int32(1))
            parcel.append(Int32(4)); parcel.append(Int32(item.bytes.count))
            parcel.append("android.app.Notification$Action"); try action.write(to: &parcel)

            var reader = parcel.reader()
            let update = try NotificationRankingUpdate(from: &reader)
            #expect(reader.isAtEnd)
            other.smartActions = [action]
            #expect(update.rankings == [ranking(release), other])
        }
    }
}
