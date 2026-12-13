import Binder

/// `android.hardware.lights.LightState`: the state to put a light in.
///
/// Matches `LightState.writeToParcel` for ``AndroidRelease/current``: the
/// color as an `int32` and, from Android 12, the player id as an `int32`.
public struct LightState: BinderParcelable, Hashable, Sendable {

    /// The color and intensity, in ARGB. The alpha channel is ignored.
    public var color: Int32

    /// The player id a player-id light shows. Not written before Android 12.
    public var playerId: Int32

    public init(color: Int32, playerId: Int32 = 0) {
        self.color = color
        self.playerId = playerId
    }

    public init(from reader: inout Parcel.Reader) throws {
        let color = try reader.readInt32()
        self.init(color: color, playerId: AndroidRelease.current >= .android12 ? try reader.readInt32() : 0)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(color)
        if AndroidRelease.current >= .android12 { parcel.append(playerId) }
    }
}
