import Binder

/// `android.os.VibrationAttributes`: what a vibration is for, which decides
/// which of the user's settings apply to it.
///
/// Matches `VibrationAttributes.writeToParcel` for ``AndroidRelease/current``:
///
/// | Release | Fields |
/// |---|---|
/// | 11 | the usage, flags and audio attributes |
/// | 12 | the usage, original audio usage and flags |
/// | 15 only | the same, then the category |
public struct VibrationAttributes: BinderParcelable, Equatable, Sendable {

    /// `USAGE_*`, whose low four bits are the `USAGE_CLASS_*`.
    public var usage: Int32

    /// `AudioAttributes.USAGE_*`, when made from audio attributes. Android 12
    /// and later.
    public var originalAudioUsage: Int32 = 0

    /// `FLAG_*`.
    public var flags: Int32

    /// Android 11 only.
    public var audioAttributes: AudioAttributes?

    /// `CATEGORY_*`. Android 15 only.
    public var category: Int32 = 0

    public init(usage: Int32 = 0, flags: Int32 = 0) {
        self.usage = usage
        self.flags = flags
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(usage: try reader.readInt32())
        if release >= .android12 { originalAudioUsage = try reader.readInt32() }
        flags = try reader.readInt32()
        if release < .android12 { audioAttributes = try reader.readParcelable(AudioAttributes.self) }
        if release == .android15 { category = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(usage)
        if release >= .android12 { parcel.append(originalAudioUsage) }
        parcel.append(flags)
        if release < .android12 { try parcel.appendParcelable(audioAttributes) }
        if release == .android15 { parcel.append(category) }
    }
}
