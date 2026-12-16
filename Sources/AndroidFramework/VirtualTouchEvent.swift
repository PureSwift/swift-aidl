import Binder

/// `android.hardware.input.VirtualTouchEvent`: where a finger is on a virtual
/// touchscreen. Added in Android 13.
///
/// Matches `VirtualTouchEvent.writeToParcel` for ``AndroidRelease/current``.
/// Android 14 adds the event time.
public struct VirtualTouchEvent: BinderParcelable, Hashable, Sendable {

    /// Tells fingers apart, from `0` to `15`.
    public var pointerId: Int32

    /// `TOOL_TYPE_FINGER` (`1`) or `TOOL_TYPE_PALM` (`5`).
    public var toolType: Int32

    /// `ACTION_DOWN` (`0`), `ACTION_UP` (`1`), `ACTION_MOVE` (`2`) or
    /// `ACTION_CANCEL` (`3`). Java takes the last only with a palm.
    public var action: Int32

    public var x: Float
    public var y: Float

    /// From `0` to `255`, or `nil` when not given, which is written as NaN.
    public var pressure: Float?

    /// The length of the touch, or `nil` when not given, which is written as
    /// NaN.
    public var majorAxisSize: Float?

    /// Nanoseconds of uptime. Not written before Android 14.
    public var eventTimeNanos: Int64

    public init(
        pointerId: Int32, toolType: Int32 = 1, action: Int32, x: Float, y: Float, pressure: Float? = nil,
        majorAxisSize: Float? = nil, eventTimeNanos: Int64 = 0
    ) {
        self.pointerId = pointerId
        self.toolType = toolType
        self.action = action
        self.x = x
        self.y = y
        self.pressure = pressure
        self.majorAxisSize = majorAxisSize
        self.eventTimeNanos = eventTimeNanos
    }

    public init(from reader: inout Parcel.Reader) throws {
        pointerId = try reader.readInt32()
        toolType = try reader.readInt32()
        action = try reader.readInt32()
        x = try reader.readFloat()
        y = try reader.readFloat()
        let (pressure, size) = (try reader.readFloat(), try reader.readFloat())
        self.pressure = pressure.isNaN ? nil : pressure
        majorAxisSize = size.isNaN ? nil : size
        eventTimeNanos = AndroidRelease.current >= .android14 ? try reader.readInt64() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(pointerId)
        parcel.append(toolType)
        parcel.append(action)
        parcel.appendFloat(x)
        parcel.appendFloat(y)
        parcel.appendFloat(pressure ?? .nan)
        parcel.appendFloat(majorAxisSize ?? .nan)
        if AndroidRelease.current >= .android14 { parcel.append(eventTimeNanos) }
    }
}
