@testable import AndroidFramework
import Binder
import Testing

/// `NotificationChannel`, `AudioAttributes` and `VibrationEffect`, as their
/// Java `writeToParcel` writes them in each release.
@Suite struct NotificationChannelTests {

    private var channel: NotificationChannel {
        var channel = NotificationChannel(id: "messages", name: "Messages", importance: 4)
        channel.sound = "content://settings/system/notification_sound"
        channel.vibrationPattern = [0, 250, 250, 250]
        channel.vibrationEnabled = true
        channel.audioAttributes = AudioAttributes(usage: 5, contentType: 4)
        channel.deletedTime = 1_700_000_000_000
        channel.importanceLockedDefaultApp = true
        channel.vibrationEffect = .composed(
            segments: [.other(.lengthPrefixed(type: 4, bytes: [1, 0, 0, 0, 2, 0, 0, 0]))], repeatIndex: -1
        )
        return channel
    }

    /// Everything before the fields that moved or were added in later releases.
    private func expectedHead(_ parcel: inout Parcel, vibrationInline: Bool) {
        parcel.append(Int32(1)); parcel.append("messages")
        parcel.append(Int32(1)); parcel.append("Messages")
        parcel.append(Int32(0))  // description
        parcel.append(Int32(4))  // importance
        parcel.append(Int32(0))  // bypassDnd
        parcel.append(Int32(-1000))  // lockscreenVisibility
        parcel.append(Int32(1)); parcel.append(Int32(1)); parcel.appendString8("content://settings/system/notification_sound")
        parcel.append(Int32(0))  // lights
        if vibrationInline { appendPattern(&parcel) }
        parcel.append(Int32(0))  // userLockedFields
        parcel.append(Int32(0))  // userVisibleTaskShown
        parcel.append(Int32(1))  // vibrationEnabled
        parcel.append(Int32(1))  // showBadge
        parcel.append(Int32(0))  // deleted
        parcel.append(Int32(0))  // group
        parcel.append(Int32(1))  // audio attributes
        parcel.append(Int32(5)); parcel.append(Int32(4)); parcel.append(Int32(-1)); parcel.append(Int32(0))
        parcel.append(Int32(0)); parcel.append(Int32(0))  // unflattened, no tags
        parcel.append(Int32(-1977))  // no bundle
        parcel.append(Int32(0))  // lightColor
        parcel.append(Int32(0))  // blockableSystem
        parcel.append(Int32(-1))  // allowBubbles
    }

    private func appendPattern(_ parcel: inout Parcel) {
        parcel.append(Int32(4))
        for value: Int64 in [0, 250, 250, 250] { parcel.append(value) }
    }

    private func expectedConversation(_ parcel: inout Parcel) {
        parcel.append(Int32(-1000))  // originalImportance
        parcel.appendNullString()  // parentId
        parcel.appendNullString()  // conversationId
        parcel.append(Int32(0))  // demoted
        parcel.append(Int32(0))  // importantConversation
    }

    private func expected(_ release: AndroidRelease) -> Parcel {
        var parcel = Parcel()
        expectedHead(&parcel, vibrationInline: release < .android15)
        if release < .android13 { parcel.append(Int32(0)) }  // importanceLockedByOEM
        expectedConversation(&parcel)
        if release >= .android12 { parcel.append(Int64(1_700_000_000_000)) }
        if release >= .android13 { parcel.append(Int32(1)) }  // importanceLockedDefaultApp
        if release >= .android15 {
            appendPattern(&parcel)
            parcel.append(Int32(1))  // vibration effect
            if release >= .android16 { parcel.append(Int32(1)) }  // composed token
            parcel.append(Int32(1))  // one segment
            parcel.append(Int32(4)); parcel.append(Int32(8)); parcel.append(Int32(1)); parcel.append(Int32(2))
            parcel.append(Int32(-1))  // repeatIndex
        }
        return parcel
    }

    @Test(arguments: AndroidRelease.allCases)
    func matchesJava(release: AndroidRelease) throws {
        let channel = channel
        try AndroidRelease.$scoped.withValue(release) {
            var parcel = Parcel()
            try channel.write(to: &parcel)
            #expect(parcel.bytes == expected(release).bytes)
            var reader = parcel.reader()
            var read = try NotificationChannel(from: &reader)
            #expect(reader.isAtEnd)
            // Fields the release doesn't carry come back as defaults.
            var sent = channel
            if release < .android12 { sent.deletedTime = 0 }
            if release < .android13 { sent.importanceLockedDefaultApp = false }
            if release < .android15 { sent.vibrationEffect = nil }
            read.importanceLockedByOEM = false
            #expect(read == sent)
        }
    }

    @Test func audioAttributesWithFlattenedTagsAndBundle() throws {
        var attributes = AudioAttributes(usage: 4)
        attributes.formattedTags = "a;b"
        attributes.bundle = AndroidFramework.Bundle(["k": .int(1)])
        var parcel = Parcel()
        try attributes.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try AudioAttributes(from: &reader) == attributes)
        #expect(reader.isAtEnd)

        attributes.formattedTags = nil
        attributes.tags = ["x", "y"]
        parcel = Parcel()
        try attributes.write(to: &parcel)
        reader = parcel.reader()
        #expect(try AudioAttributes(from: &reader) == attributes)
    }

    @Test func vendorEffectNeedsAndroid16() throws {
        let effect = VibrationEffect.vendor(
            data: PersistableBundle(["id": .int(7)]), effectStrength: 2, scale: 1, adaptiveScale: 0.5
        )
        try AndroidRelease.$scoped.withValue(.android16) {
            var parcel = Parcel()
            try effect.write(to: &parcel)
            var reader = parcel.reader()
            #expect(try VibrationEffect(from: &reader) == effect)
            #expect(reader.isAtEnd)
        }
        AndroidRelease.$scoped.withValue(.android15) {
            var parcel = Parcel()
            #expect(throws: VibrationEffectError.vendorEffectBeforeAndroid16) { try effect.write(to: &parcel) }
        }
    }
}
