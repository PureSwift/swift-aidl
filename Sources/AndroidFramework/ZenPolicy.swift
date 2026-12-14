import Binder

/// `android.service.notification.ZenPolicy`: what a Do Not Disturb mode
/// lets through and what it hides.
///
/// Matches `ZenPolicy.writeToParcel` for ``AndroidRelease/current``: the
/// priority categories and visual effects, each with `writeList` (a count,
/// then each state as a `VAL_INTEGER` value), then the senders as `int32`s:
/// calls then messages before Android 15, messages then calls from Android
/// 15, then conversations, then, from Android 15, the channel policy.
///
/// On Android 15 the channel policy and the new order depend on the
/// `android.app.modes_api` flag, which is enabled in the Android 15 release
/// configuration. Java trims the lists to the known categories and effects
/// when it reads them from Android 14; these are kept as written.
public struct ZenPolicy: BinderParcelable, Hashable, Sendable {

    /// `STATE_UNSET`, `STATE_ALLOW` or `STATE_DISALLOW`, indexed by
    /// `PRIORITY_CATEGORY_*`, such as `PRIORITY_CATEGORY_ALARMS` (`5`).
    public var priorityCategories: [Int32]

    /// `STATE_*`, indexed by `VISUAL_EFFECT_*`, such as
    /// `VISUAL_EFFECT_FULL_SCREEN_INTENT` (`0`).
    public var visualEffects: [Int32]

    /// `PEOPLE_TYPE_*`, such as `PEOPLE_TYPE_STARRED` (`3`).
    public var priorityCalls: Int32

    /// `PEOPLE_TYPE_*`.
    public var priorityMessages: Int32

    /// `CONVERSATION_SENDERS_*`, such as `CONVERSATION_SENDERS_IMPORTANT`
    /// (`2`).
    public var conversationSenders: Int32

    /// `CHANNEL_POLICY_*`, such as `CHANNEL_POLICY_PRIORITY` (`1`). Not
    /// written before Android 15.
    public var allowChannels: Int32

    public init(
        priorityCategories: [Int32] = Array(repeating: 0, count: 9), visualEffects: [Int32] = Array(repeating: 0, count: 7),
        priorityCalls: Int32 = 0, priorityMessages: Int32 = 0, conversationSenders: Int32 = 0, allowChannels: Int32 = 0
    ) {
        self.priorityCategories = priorityCategories
        self.visualEffects = visualEffects
        self.priorityCalls = priorityCalls
        self.priorityMessages = priorityMessages
        self.conversationSenders = conversationSenders
        self.allowChannels = allowChannels
    }

    public init(from reader: inout Parcel.Reader) throws {
        let modes = AndroidRelease.current >= .android15
        func states() throws -> [Int32] {
            try (reader.readArray({ try Bundle.Value(from: &$0) }) ?? []).map {
                guard case let .int(state) = $0 else { throw ZenPolicyError.unexpectedValue }
                return state
            }
        }
        self.init(priorityCategories: try states(), visualEffects: try states())
        if modes {
            priorityMessages = try reader.readInt32()
            priorityCalls = try reader.readInt32()
        } else {
            priorityCalls = try reader.readInt32()
            priorityMessages = try reader.readInt32()
        }
        conversationSenders = try reader.readInt32()
        if modes { allowChannels = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let modes = AndroidRelease.current >= .android15
        for states in [priorityCategories, visualEffects] {
            parcel.append(Int32(states.count))
            for state in states { try Bundle.Value.int(state).write(to: &parcel) }
        }
        if modes {
            parcel.append(priorityMessages)
            parcel.append(priorityCalls)
        } else {
            parcel.append(priorityCalls)
            parcel.append(priorityMessages)
        }
        parcel.append(conversationSenders)
        if modes { parcel.append(allowChannels) }
    }
}

/// Errors reading a ``ZenPolicy`` or ``ZenDeviceEffects``.
public enum ZenPolicyError: Error, Equatable, Sendable {

    /// A list element of another type than Java's typed read takes: an
    /// `Integer` state or a `String` effect.
    case unexpectedValue
}

/// `android.service.notification.ZenDeviceEffects`: how a Do Not Disturb
/// mode changes the device, such as dimming the wallpaper. Added in
/// Android 15.
///
/// Matches `ZenDeviceEffects.writeToParcel` for ``AndroidRelease/current``:
/// ten flags from ``grayscale`` through ``maximizeDoze``, then, from Android
/// 16, ``nightLight``, each an `int32`, then the extra effects with
/// `writeArray`: a count, then each as a `VAL_STRING` value.
public struct ZenDeviceEffects: BinderParcelable, Hashable, Sendable {

    public var grayscale: Bool
    public var suppressAmbientDisplay: Bool
    public var dimWallpaper: Bool
    public var nightMode: Bool
    public var disableAutoBrightness: Bool
    public var disableTapToWake: Bool
    public var disableTiltToWake: Bool
    public var disableTouch: Bool
    public var minimizeRadioUsage: Bool
    public var maximizeDoze: Bool

    /// Not written before Android 16.
    public var nightLight: Bool

    /// Effects the system does not define, for a device's own use. Java
    /// keeps a set and writes it in its order; these are written in the
    /// order given.
    public var extraEffects: [String]

    public init(
        grayscale: Bool = false, suppressAmbientDisplay: Bool = false, dimWallpaper: Bool = false,
        nightMode: Bool = false, disableAutoBrightness: Bool = false, disableTapToWake: Bool = false,
        disableTiltToWake: Bool = false, disableTouch: Bool = false, minimizeRadioUsage: Bool = false,
        maximizeDoze: Bool = false, nightLight: Bool = false, extraEffects: [String] = []
    ) {
        self.grayscale = grayscale
        self.suppressAmbientDisplay = suppressAmbientDisplay
        self.dimWallpaper = dimWallpaper
        self.nightMode = nightMode
        self.disableAutoBrightness = disableAutoBrightness
        self.disableTapToWake = disableTapToWake
        self.disableTiltToWake = disableTiltToWake
        self.disableTouch = disableTouch
        self.minimizeRadioUsage = minimizeRadioUsage
        self.maximizeDoze = maximizeDoze
        self.nightLight = nightLight
        self.extraEffects = extraEffects
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            grayscale: try reader.readBool(), suppressAmbientDisplay: try reader.readBool(),
            dimWallpaper: try reader.readBool(), nightMode: try reader.readBool(),
            disableAutoBrightness: try reader.readBool(), disableTapToWake: try reader.readBool(),
            disableTiltToWake: try reader.readBool(), disableTouch: try reader.readBool(),
            minimizeRadioUsage: try reader.readBool(), maximizeDoze: try reader.readBool()
        )
        if AndroidRelease.current >= .android16 { nightLight = try reader.readBool() }
        // `Set.of` rejects a null array.
        guard let values = try reader.readArray({ try Bundle.Value(from: &$0) }) else {
            throw ParcelError.invalidLength(-1)
        }
        extraEffects = try values.map {
            guard case let .string(effect) = $0 else { throw ZenPolicyError.unexpectedValue }
            return effect
        }
    }

    public func write(to parcel: inout Parcel) throws {
        var flags = [
            grayscale, suppressAmbientDisplay, dimWallpaper, nightMode, disableAutoBrightness, disableTapToWake,
            disableTiltToWake, disableTouch, minimizeRadioUsage, maximizeDoze,
        ]
        if AndroidRelease.current >= .android16 { flags.append(nightLight) }
        for flag in flags { parcel.append(flag) }
        parcel.append(Int32(extraEffects.count))
        for effect in extraEffects { try Bundle.Value.string(effect).write(to: &parcel) }
    }
}
