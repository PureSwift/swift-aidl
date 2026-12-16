import Binder

/// `android.window.BackMotionEvent`: how far a back gesture has come.
///
/// Matches `BackMotionEvent.writeToParcel` for ``AndroidRelease/current``,
/// from Android 14, which added it:
///
/// | Release | Change |
/// |---|---|
/// | 14 | touch position, progress, velocity, edge and departing target |
/// | 15 | ``triggersBack`` added after the velocity |
/// | 16 | the velocity removed; ``frameTimeMillis`` added at the end |
public struct BackMotionEvent: BinderParcelable, Equatable, Sendable {

    public var touchX: Float
    public var touchY: Float

    /// From `0` to `1`.
    public var progress: Float

    /// In pixels a second. Android 14 and 15.
    public var velocityX: Float = 0
    public var velocityY: Float = 0

    /// Letting go now goes back. Android 15 and later.
    public var triggersBack = false

    /// `BackEvent.EDGE_*`.
    public var swipeEdge: Int32

    /// The app or window that goes away.
    public var departingAnimationTarget: RemoteAnimationTarget?

    /// Android 16 and later.
    public var frameTimeMillis: Int64 = 0

    public init(
        touchX: Float, touchY: Float, progress: Float, swipeEdge: Int32,
        departingAnimationTarget: RemoteAnimationTarget? = nil
    ) {
        self.touchX = touchX
        self.touchY = touchY
        self.progress = progress
        self.swipeEdge = swipeEdge
        self.departingAnimationTarget = departingAnimationTarget
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        touchX = try reader.readFloat()
        touchY = try reader.readFloat()
        progress = try reader.readFloat()
        if release < .android16 {
            velocityX = try reader.readFloat()
            velocityY = try reader.readFloat()
        }
        if release >= .android15 { triggersBack = try reader.readBool() }
        swipeEdge = try reader.readInt32()
        departingAnimationTarget = try reader.readPresent(RemoteAnimationTarget.self)
        if release >= .android16 { frameTimeMillis = try reader.readInt64() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendFloat(touchX)
        parcel.appendFloat(touchY)
        parcel.appendFloat(progress)
        if release < .android16 {
            parcel.appendFloat(velocityX)
            parcel.appendFloat(velocityY)
        }
        if release >= .android15 { parcel.append(triggersBack) }
        parcel.append(swipeEdge)
        try parcel.appendPresent(departingAnimationTarget)
        if release >= .android16 { parcel.append(frameTimeMillis) }
    }
}
