import Binder

/// `android.hardware.location.ActivityChangedEvent`: changes in what the user
/// is doing.
///
/// Matches `ActivityChangedEvent.writeToParcel`, unchanged from Android 11
/// through 16: the count, then a typed array, which has the count again.
public struct ActivityChangedEvent: BinderParcelable, Hashable, Sendable {

    public var events: [ActivityRecognitionEvent]

    public init(events: [ActivityRecognitionEvent]) {
        self.events = events
    }

    public init(from reader: inout Parcel.Reader) throws {
        events = try reader.readCounted { try $0.readTypedArray(ActivityRecognitionEvent.self) }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(events.count))
        try parcel.appendTypedArray(events)
    }
}

/// `android.hardware.location.ActivityRecognitionEvent`: the user started or
/// stopped doing something.
///
/// Matches `ActivityRecognitionEvent.writeToParcel`, unchanged from Android
/// 11 through 16.
public struct ActivityRecognitionEvent: BinderParcelable, Hashable, Sendable {

    /// Such as `"android.activity_recognition.walking"`.
    public var activity: String?

    /// `ActivityRecognitionHardware.EVENT_TYPE_*`.
    public var eventType: Int32

    /// Since the device started.
    public var timestampNanos: Int64

    public init(activity: String?, eventType: Int32, timestampNanos: Int64) {
        self.activity = activity
        self.eventType = eventType
        self.timestampNanos = timestampNanos
    }

    public init(from reader: inout Parcel.Reader) throws {
        activity = try reader.readString()
        eventType = try reader.readInt32()
        timestampNanos = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(activity)
        parcel.append(eventType)
        parcel.append(timestampNanos)
    }
}
