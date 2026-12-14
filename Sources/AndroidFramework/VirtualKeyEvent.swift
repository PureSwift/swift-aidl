import Binder

/// `android.hardware.input.VirtualKeyEvent`: a key event from a virtual
/// keyboard. Added in Android 13.
///
/// Matches `VirtualKeyEvent.writeToParcel` for ``AndroidRelease/current``:
/// the action and key code as `int32`s, then, from Android 14, the event time
/// as an `int64`.
public struct VirtualKeyEvent: BinderParcelable, Hashable, Sendable {

    /// `ACTION_DOWN` (`0`) or `ACTION_UP` (`1`).
    public var action: Int32

    /// `KeyEvent.KEYCODE_*`.
    public var keyCode: Int32

    /// Nanoseconds of uptime. Not written before Android 14.
    public var eventTimeNanos: Int64

    public init(action: Int32, keyCode: Int32, eventTimeNanos: Int64 = 0) {
        self.action = action
        self.keyCode = keyCode
        self.eventTimeNanos = eventTimeNanos
    }

    public init(from reader: inout Parcel.Reader) throws {
        action = try reader.readInt32()
        keyCode = try reader.readInt32()
        eventTimeNanos = AndroidRelease.current >= .android14 ? try reader.readInt64() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(action)
        parcel.append(keyCode)
        if AndroidRelease.current >= .android14 { parcel.append(eventTimeNanos) }
    }
}
