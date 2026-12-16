import Binder

/// `android.app.GameModeConfiguration`: what a game mode changes in how a
/// game runs.
///
/// Matches `GameModeConfiguration.writeToParcel`, unchanged from Android 14,
/// which added it, through 16.
public struct GameModeConfiguration: BinderParcelable, Hashable, Sendable {

    /// How much to scale the game's resolution by, from `0.1` to `1`.
    public var scalingFactor: Float

    /// The frame rate to hold the game to, or `0` for none.
    public var fpsOverride: Int32

    public init(scalingFactor: Float, fpsOverride: Int32 = 0) {
        self.scalingFactor = scalingFactor
        self.fpsOverride = fpsOverride
    }

    public init(from reader: inout Parcel.Reader) throws {
        scalingFactor = try reader.readFloat()
        fpsOverride = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendFloat(scalingFactor)
        parcel.append(fpsOverride)
    }
}
