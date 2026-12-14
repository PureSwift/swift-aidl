import Binder

/// `android.app.GameState`: what a game is doing, as it reports it to the
/// system. Added in Android 13.
///
/// Matches `GameState.writeToParcel`, unchanged from Android 13 through 16:
/// whether it is loading, then the mode, label and quality, all `int32`s.
public struct GameState: BinderParcelable, Hashable, Sendable {

    public var isLoading: Bool

    /// `GameState.MODE_*`, such as `MODE_CONTENT` (`4`).
    public var mode: Int32

    /// The game's own number for the level or scene, or `-1`.
    public var label: Int32

    /// The game's own number for its quality level, or `-1`.
    public var quality: Int32

    public init(isLoading: Bool, mode: Int32, label: Int32 = -1, quality: Int32 = -1) {
        self.isLoading = isLoading
        self.mode = mode
        self.label = label
        self.quality = quality
    }

    public init(from reader: inout Parcel.Reader) throws {
        isLoading = try reader.readBool()
        mode = try reader.readInt32()
        label = try reader.readInt32()
        quality = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(isLoading)
        parcel.append(mode)
        parcel.append(label)
        parcel.append(quality)
    }
}
