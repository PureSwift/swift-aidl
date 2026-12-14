import Binder

/// `android.os.BatterySaverPolicyConfig`: what battery saver turns off or
/// limits.
///
/// Matches `BatterySaverPolicyConfig.writeToParcel` for
/// ``AndroidRelease/current``: the brightness factor as a `float`, three
/// flags, the device-specific settings as a count followed by each key and
/// value string, the twelve flags from `disableAnimation` through
/// `forceBackgroundCheck` (with `disableSoundTrigger` after
/// `disableOptionalSensors` in Android 11 only), the location mode as an
/// `int32`, then, from Android 12, the sound trigger mode. Each flag is an
/// `int32`.
///
/// Java clamps the brightness factor and the modes to their ranges when it
/// reads them; these are kept as written.
public struct BatterySaverPolicyConfig: BinderParcelable, Equatable, Sendable {

    /// A key and value in ``deviceSpecificSettings``.
    public struct Setting: Hashable, Sendable {
        public var key: String
        public var value: String

        public init(key: String, value: String) {
            self.key = key
            self.value = value
        }
    }

    /// From `0` to `1`.
    public var adjustBrightnessFactor: Float
    public var advertiseIsEnabled: Bool
    public var deferFullBackup: Bool
    public var deferKeyValueBackup: Bool

    /// Java keeps these in a map and writes them in its order; these are
    /// written in the order given.
    public var deviceSpecificSettings: [Setting]
    public var disableAnimation: Bool
    public var disableAod: Bool
    public var disableLaunchBoost: Bool
    public var disableOptionalSensors: Bool

    /// Written in Android 11 only; Android 12 replaced it with
    /// ``soundTriggerMode``.
    public var disableSoundTrigger: Bool
    public var disableVibration: Bool
    public var enableAdjustBrightness: Bool
    public var enableDataSaver: Bool
    public var enableFirewall: Bool
    public var enableNightMode: Bool
    public var enableQuickDoze: Bool
    public var forceAllAppsStandby: Bool
    public var forceBackgroundCheck: Bool

    /// `PowerManager.LOCATION_MODE_*`, from `0` to `4`.
    public var locationMode: Int32

    /// `PowerManager.SOUND_TRIGGER_MODE_*`, from `0` (all enabled) to `2`
    /// (all disabled). Not written before Android 12.
    public var soundTriggerMode: Int32

    public init(
        adjustBrightnessFactor: Float = 1, advertiseIsEnabled: Bool = false, deferFullBackup: Bool = false,
        deferKeyValueBackup: Bool = false, deviceSpecificSettings: [Setting] = [], disableAnimation: Bool = false,
        disableAod: Bool = false, disableLaunchBoost: Bool = false, disableOptionalSensors: Bool = false,
        disableSoundTrigger: Bool = false, disableVibration: Bool = false, enableAdjustBrightness: Bool = false,
        enableDataSaver: Bool = false, enableFirewall: Bool = false, enableNightMode: Bool = false,
        enableQuickDoze: Bool = false, forceAllAppsStandby: Bool = false, forceBackgroundCheck: Bool = false,
        locationMode: Int32 = 0, soundTriggerMode: Int32 = 0
    ) {
        self.adjustBrightnessFactor = adjustBrightnessFactor
        self.advertiseIsEnabled = advertiseIsEnabled
        self.deferFullBackup = deferFullBackup
        self.deferKeyValueBackup = deferKeyValueBackup
        self.deviceSpecificSettings = deviceSpecificSettings
        self.disableAnimation = disableAnimation
        self.disableAod = disableAod
        self.disableLaunchBoost = disableLaunchBoost
        self.disableOptionalSensors = disableOptionalSensors
        self.disableSoundTrigger = disableSoundTrigger
        self.disableVibration = disableVibration
        self.enableAdjustBrightness = enableAdjustBrightness
        self.enableDataSaver = enableDataSaver
        self.enableFirewall = enableFirewall
        self.enableNightMode = enableNightMode
        self.enableQuickDoze = enableQuickDoze
        self.forceAllAppsStandby = forceAllAppsStandby
        self.forceBackgroundCheck = forceBackgroundCheck
        self.locationMode = locationMode
        self.soundTriggerMode = soundTriggerMode
    }

    public init(from reader: inout Parcel.Reader) throws {
        let android11 = AndroidRelease.current < .android12
        self.init(adjustBrightnessFactor: try reader.readFloat())
        advertiseIsEnabled = try reader.readBool()
        deferFullBackup = try reader.readBool()
        deferKeyValueBackup = try reader.readBool()
        let count = try reader.readInt32()
        guard count >= 0 else { throw ParcelError.invalidLength(count) }
        deviceSpecificSettings = try (0..<count).map { _ in
            Setting(key: try reader.readString() ?? "", value: try reader.readString() ?? "")
        }
        disableAnimation = try reader.readBool()
        disableAod = try reader.readBool()
        disableLaunchBoost = try reader.readBool()
        disableOptionalSensors = try reader.readBool()
        if android11 { disableSoundTrigger = try reader.readBool() }
        disableVibration = try reader.readBool()
        enableAdjustBrightness = try reader.readBool()
        enableDataSaver = try reader.readBool()
        enableFirewall = try reader.readBool()
        enableNightMode = try reader.readBool()
        enableQuickDoze = try reader.readBool()
        forceAllAppsStandby = try reader.readBool()
        forceBackgroundCheck = try reader.readBool()
        locationMode = try reader.readInt32()
        if !android11 { soundTriggerMode = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let android11 = AndroidRelease.current < .android12
        parcel.appendFloat(adjustBrightnessFactor)
        for flag in [advertiseIsEnabled, deferFullBackup, deferKeyValueBackup] { parcel.append(flag) }
        parcel.append(Int32(deviceSpecificSettings.count))
        for setting in deviceSpecificSettings {
            parcel.append(setting.key)
            parcel.append(setting.value)
        }
        var flags = [disableAnimation, disableAod, disableLaunchBoost, disableOptionalSensors]
        if android11 { flags.append(disableSoundTrigger) }
        flags += [
            disableVibration, enableAdjustBrightness, enableDataSaver, enableFirewall, enableNightMode,
            enableQuickDoze, forceAllAppsStandby, forceBackgroundCheck,
        ]
        for flag in flags { parcel.append(flag) }
        parcel.append(locationMode)
        if !android11 { parcel.append(soundTriggerMode) }
    }
}
