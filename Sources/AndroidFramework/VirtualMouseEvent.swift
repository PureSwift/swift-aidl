import Binder

/// `android.hardware.input.VirtualMouseButtonEvent`: a press or release of a
/// virtual mouse's button. Added in Android 13.
///
/// Matches `VirtualMouseButtonEvent.writeToParcel` for
/// ``AndroidRelease/current``. Android 14 adds the event time.
public struct VirtualMouseButtonEvent: BinderParcelable, Hashable, Sendable {

    /// `ACTION_BUTTON_PRESS` (`11`) or `ACTION_BUTTON_RELEASE` (`12`).
    public var action: Int32

    /// `MotionEvent.BUTTON_*`: primary (`1`), secondary (`2`), tertiary (`4`),
    /// back (`8`) or forward (`16`).
    public var buttonCode: Int32

    /// Nanoseconds of uptime. Not written before Android 14.
    public var eventTimeNanos: Int64

    public init(action: Int32, buttonCode: Int32, eventTimeNanos: Int64 = 0) {
        self.action = action
        self.buttonCode = buttonCode
        self.eventTimeNanos = eventTimeNanos
    }

    public init(from reader: inout Parcel.Reader) throws {
        action = try reader.readInt32()
        buttonCode = try reader.readInt32()
        eventTimeNanos = AndroidRelease.current >= .android14 ? try reader.readInt64() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(action)
        parcel.append(buttonCode)
        if AndroidRelease.current >= .android14 { parcel.append(eventTimeNanos) }
    }
}

/// `android.hardware.input.VirtualMouseRelativeEvent`: how far a virtual mouse
/// moved. Added in Android 13.
///
/// Matches `VirtualMouseRelativeEvent.writeToParcel` for
/// ``AndroidRelease/current``. Android 14 adds the event time.
public struct VirtualMouseRelativeEvent: BinderParcelable, Hashable, Sendable {

    public var relativeX: Float
    public var relativeY: Float

    /// Nanoseconds of uptime. Not written before Android 14.
    public var eventTimeNanos: Int64

    public init(relativeX: Float, relativeY: Float, eventTimeNanos: Int64 = 0) {
        self.relativeX = relativeX
        self.relativeY = relativeY
        self.eventTimeNanos = eventTimeNanos
    }

    public init(from reader: inout Parcel.Reader) throws {
        relativeX = try reader.readFloat()
        relativeY = try reader.readFloat()
        eventTimeNanos = AndroidRelease.current >= .android14 ? try reader.readInt64() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendFloat(relativeX)
        parcel.appendFloat(relativeY)
        if AndroidRelease.current >= .android14 { parcel.append(eventTimeNanos) }
    }
}

/// `android.hardware.input.VirtualMouseScrollEvent`: how far a virtual mouse's
/// wheel turned. Added in Android 13.
///
/// Matches `VirtualMouseScrollEvent.writeToParcel` for
/// ``AndroidRelease/current``. Android 14 adds the event time.
public struct VirtualMouseScrollEvent: BinderParcelable, Hashable, Sendable {

    /// From `-1`, left, to `1`, right.
    public var xAxisMovement: Float

    /// From `-1`, down, to `1`, up.
    public var yAxisMovement: Float

    /// Nanoseconds of uptime. Not written before Android 14.
    public var eventTimeNanos: Int64

    public init(xAxisMovement: Float = 0, yAxisMovement: Float = 0, eventTimeNanos: Int64 = 0) {
        self.xAxisMovement = xAxisMovement
        self.yAxisMovement = yAxisMovement
        self.eventTimeNanos = eventTimeNanos
    }

    public init(from reader: inout Parcel.Reader) throws {
        xAxisMovement = try reader.readFloat()
        yAxisMovement = try reader.readFloat()
        eventTimeNanos = AndroidRelease.current >= .android14 ? try reader.readInt64() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendFloat(xAxisMovement)
        parcel.appendFloat(yAxisMovement)
        if AndroidRelease.current >= .android14 { parcel.append(eventTimeNanos) }
    }
}
