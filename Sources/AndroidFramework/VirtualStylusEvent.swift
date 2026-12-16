import Binder

/// `android.hardware.input.VirtualStylusButtonEvent`: a press or release of a
/// virtual stylus's button.
///
/// Matches `VirtualStylusButtonEvent.writeToParcel`, unchanged from Android
/// 15, which added it, through 16.
public struct VirtualStylusButtonEvent: BinderParcelable, Hashable, Sendable {

    /// `ACTION_BUTTON_PRESS` (`11`) or `ACTION_BUTTON_RELEASE` (`12`).
    public var action: Int32

    /// `BUTTON_STYLUS_PRIMARY` (`32`) or `BUTTON_STYLUS_SECONDARY` (`64`).
    public var buttonCode: Int32

    /// Nanoseconds of uptime.
    public var eventTimeNanos: Int64

    public init(action: Int32, buttonCode: Int32, eventTimeNanos: Int64 = 0) {
        self.action = action
        self.buttonCode = buttonCode
        self.eventTimeNanos = eventTimeNanos
    }

    public init(from reader: inout Parcel.Reader) throws {
        action = try reader.readInt32()
        buttonCode = try reader.readInt32()
        eventTimeNanos = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(action)
        parcel.append(buttonCode)
        parcel.append(eventTimeNanos)
    }
}

/// `android.hardware.input.VirtualStylusMotionEvent`: where a virtual stylus
/// is.
///
/// Matches `VirtualStylusMotionEvent.writeToParcel`, unchanged from Android
/// 15, which added it, through 16. Unlike in ``VirtualTouchEvent``, the
/// position and pressure are integers.
public struct VirtualStylusMotionEvent: BinderParcelable, Hashable, Sendable {

    /// `TOOL_TYPE_STYLUS` (`2`) or `TOOL_TYPE_ERASER` (`4`).
    public var toolType: Int32

    /// `ACTION_DOWN` (`0`), `ACTION_UP` (`1`) or `ACTION_MOVE` (`2`).
    public var action: Int32

    public var x: Int32
    public var y: Int32

    /// From `0`, for hovering, to `255`.
    public var pressure: Int32

    /// In degrees, from `-90` to `90`.
    public var tiltX: Int32
    public var tiltY: Int32

    /// Nanoseconds of uptime.
    public var eventTimeNanos: Int64

    public init(
        toolType: Int32 = 2, action: Int32, x: Int32, y: Int32, pressure: Int32 = 255, tiltX: Int32 = 0,
        tiltY: Int32 = 0, eventTimeNanos: Int64 = 0
    ) {
        self.toolType = toolType
        self.action = action
        self.x = x
        self.y = y
        self.pressure = pressure
        self.tiltX = tiltX
        self.tiltY = tiltY
        self.eventTimeNanos = eventTimeNanos
    }

    public init(from reader: inout Parcel.Reader) throws {
        toolType = try reader.readInt32()
        action = try reader.readInt32()
        x = try reader.readInt32()
        y = try reader.readInt32()
        pressure = try reader.readInt32()
        tiltX = try reader.readInt32()
        tiltY = try reader.readInt32()
        eventTimeNanos = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        for value in [toolType, action, x, y, pressure, tiltX, tiltY] { parcel.append(value) }
        parcel.append(eventTimeNanos)
    }
}
