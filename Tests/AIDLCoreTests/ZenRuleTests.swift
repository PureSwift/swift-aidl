import Binder
import Testing
@testable import AndroidFramework

/// `AutomaticZenRule`, `ZenPolicy`, `ZenDeviceEffects` and
/// `NotificationManager.Policy` against their Java `writeToParcel` layouts.
@Suite struct ZenRuleTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on release: AndroidRelease, expected: (inout Parcel) throws -> Void
    ) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in
            var expectedParcel = Parcel()
            try expected(&expectedParcel)
            var parcel = Parcel()
            try value.write(to: &parcel)
            #expect(parcel.bytes == expectedParcel.bytes, "\(T.self) on \(release)")
            var reader = parcel.reader()
            #expect(try T(from: &reader) == value, "\(T.self) on \(release)")
            #expect(reader.isAtEnd)
        }
    }

    private static let policy = ZenPolicy(
        priorityCategories: [1, 0, 2], visualEffects: [2], priorityCalls: 3, priorityMessages: 2,
        conversationSenders: 1, allowChannels: 1
    )

    private static func states(_ states: [Int32], to parcel: inout Parcel) throws {
        parcel.append(Int32(states.count))
        for state in states { try Bundle.Value.int(state).write(to: &parcel) }
    }

    @Test func zenPolicySwapsSendersInAndroid15() throws {
        var older = Self.policy
        older.allowChannels = 0
        try Self.check(older, on: .android14) {
            try Self.states([1, 0, 2], to: &$0); try Self.states([2], to: &$0)
            for value: Int32 in [3, 2, 1] { $0.append(value) }
        }
        try Self.check(Self.policy, on: .android15) {
            try Self.states([1, 0, 2], to: &$0); try Self.states([2], to: &$0)
            for value: Int32 in [2, 3, 1, 1] { $0.append(value) }
        }
    }

    @Test func zenDeviceEffectsAddsNightLightInAndroid16() throws {
        var effects = ZenDeviceEffects(grayscale: true, dimWallpaper: true, extraEffects: ["com.example.quiet"])
        func tail(_ parcel: inout Parcel) throws {
            parcel.append(Int32(1)); try Bundle.Value.string("com.example.quiet").write(to: &parcel)
        }
        let flags = [true, false, true, false, false, false, false, false, false, false]
        try Self.check(effects, on: .android15) { for flag in flags { $0.append(flag) }; try tail(&$0) }
        effects.nightLight = true
        try Self.check(effects, on: .android16) { for flag in flags + [true] { $0.append(flag) }; try tail(&$0) }
    }

    @Test func automaticZenRuleAcrossReleases() throws {
        let owner = ComponentName(packageName: "com.example", className: "com.example.ConditionService")
        var olderPolicy = Self.policy
        olderPolicy.allowChannels = 0
        var rule = AutomaticZenRule(
            name: "Sleeping", conditionId: "condition://com.example/sleep", owner: owner, creationTime: 1_700_000_000_000,
            zenPolicy: olderPolicy, isModified: true
        )
        func head(_ parcel: inout Parcel, string: (inout Parcel, String) -> Void) throws {
            parcel.append(Int32(1)); parcel.append(Int32(1)); string(&parcel, "Sleeping")
            parcel.append(Int32(2))
            parcel.append("android.net.Uri$StringUri"); try Uri("condition://com.example/sleep").write(to: &parcel)
            try parcel.appendParcelable(owner); parcel.appendNullString()
            parcel.append(Int64(1_700_000_000_000))
            try parcel.appendParcelable(rule.zenPolicy)
        }
        let string16: (inout Parcel, String) -> Void = { $0.append($1) }
        try Self.check(rule, on: .android11) { try head(&$0, string: string16); $0.append(Int32(1)) }
        rule.package = "com.example"
        try Self.check(rule, on: .android12) {
            try head(&$0, string: string16); $0.append(Int32(1)); $0.append("com.example")
        }
        rule.zenPolicy = Self.policy
        rule.deviceEffects = ZenDeviceEffects(grayscale: true)
        rule.allowManualInvocation = true
        rule.iconResId = 0x7F08_0002
        rule.triggerDescription = "At 10 PM"
        rule.type = .bedtime
        func modes(_ parcel: inout Parcel, string: (inout Parcel, String) -> Void) throws {
            try parcel.appendParcelable(ZenDeviceEffects(grayscale: true)); parcel.append(true)
            parcel.append(Int32(0x7F08_0002)); string(&parcel, "At 10 PM"); parcel.append(Int32(3))
        }
        try Self.check(rule, on: .android15) {
            try head(&$0, string: string16); $0.append(Int32(1)); $0.append("com.example")
            try modes(&$0, string: string16)
        }
        rule.isModified = false
        let string8: (inout Parcel, String) -> Void = { $0.appendString8($1) }
        try Self.check(rule, on: .android16) {
            try head(&$0, string: string8); $0.appendString8("com.example"); try modes(&$0, string: string8)
        }
    }

    @Test func notificationManagerPolicy() throws {
        let policy = NotificationManager.Policy(
            priorityCategories: 1 << 5 | 1 << 6, priorityCallSenders: 2, priorityMessageSenders: 1,
            suppressedVisualEffects: 1 << 2, state: 1, priorityConversationSenders: 2
        )
        try Self.check(policy, on: .android16) { for value: Int32 in [0x60, 2, 1, 4, 1, 2] { $0.append(value) } }
    }
}
