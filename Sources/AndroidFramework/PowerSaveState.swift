import Binder

/// `android.os.PowerSaveState`: what Battery Saver asks of a part of the
/// system.
///
/// Matches `PowerSaveState.writeToParcel` for ``AndroidRelease/current``.
public struct PowerSaveState: BinderParcelable, Hashable, Sendable {

    /// Battery Saver applies to this part.
    public var isBatterySaverEnabled = false

    /// Battery Saver is on.
    public var isGlobalBatterySaverEnabled = false

    /// `PowerManager.LOCATION_MODE_*`.
    public var locationMode: Int32 = 0

    /// `PowerManager.SOUND_TRIGGER_MODE_*`. Android 12 and later.
    public var soundTriggerMode: Int32 = 0

    public var brightnessFactor: Float = 0.5

    public init(isBatterySaverEnabled: Bool = false, isGlobalBatterySaverEnabled: Bool = false) {
        self.isBatterySaverEnabled = isBatterySaverEnabled
        self.isGlobalBatterySaverEnabled = isGlobalBatterySaverEnabled
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        isBatterySaverEnabled = try reader.readBool()
        isGlobalBatterySaverEnabled = try reader.readBool()
        locationMode = try reader.readInt32()
        if release >= .android12 { soundTriggerMode = try reader.readInt32() }
        brightnessFactor = try reader.readFloat()
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(isBatterySaverEnabled)
        parcel.append(isGlobalBatterySaverEnabled)
        parcel.append(locationMode)
        if release >= .android12 { parcel.append(soundTriggerMode) }
        parcel.appendFloat(brightnessFactor)
    }
}
