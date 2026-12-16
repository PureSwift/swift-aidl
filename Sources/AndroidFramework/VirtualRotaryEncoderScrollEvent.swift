import Binder

/// `android.hardware.input.VirtualRotaryEncoderScrollEvent`: how far a virtual
/// dial turned.
///
/// Matches `VirtualRotaryEncoderScrollEvent.writeToParcel` in Android 16,
/// which added it.
public struct VirtualRotaryEncoderScrollEvent: BinderParcelable, Hashable, Sendable {

    /// From `-1` to `1`.
    public var scrollAmount: Float

    /// Nanoseconds of uptime.
    public var eventTimeNanos: Int64

    public init(scrollAmount: Float, eventTimeNanos: Int64 = 0) {
        self.scrollAmount = scrollAmount
        self.eventTimeNanos = eventTimeNanos
    }

    public init(from reader: inout Parcel.Reader) throws {
        scrollAmount = try reader.readFloat()
        eventTimeNanos = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendFloat(scrollAmount)
        parcel.append(eventTimeNanos)
    }
}
