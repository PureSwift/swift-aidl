import Binder

/// `android.app.ambientcontext.AmbientContextEventRequest`: which ambient
/// events, such as coughing or snoring, an app wants detected. Android 13
/// added it.
///
/// Matches `AmbientContextEventRequest.writeToParcel`: the event types with
/// `writeArraySet`, a count and then each as a `VAL_INTEGER` value, followed
/// by the options as a typed `PersistableBundle`.
public struct AmbientContextEventRequest: BinderParcelable, Equatable, Sendable {

    /// `AmbientContextEvent.EVENT_*`, such as `EVENT_COUGH` (`1`).
    public var eventTypes: Set<Int32>

    public var options: PersistableBundle

    public init(eventTypes: Set<Int32>, options: PersistableBundle = PersistableBundle()) {
        self.eventTypes = eventTypes
        self.options = options
    }

    public init(from reader: inout Parcel.Reader) throws {
        // `readArraySet` of `readValue`s; Java's constructor rejects a null set.
        guard let values = try reader.readArray({ try Bundle.Value(from: &$0) }) else {
            throw ParcelError.invalidLength(-1)
        }
        var eventTypes = Set<Int32>()
        for value in values {
            guard case let .int(eventType) = value else { throw AmbientContextEventRequestError.nonIntegerEventType }
            eventTypes.insert(eventType)
        }
        guard let options = try reader.readPresent(PersistableBundle.self) else { throw ParcelError.invalidLength(-1) }
        self.init(eventTypes: eventTypes, options: options)
    }

    /// Writes the event types in ascending order; Java writes an `ArraySet`,
    /// which is sorted by hash, and for an `Integer` that is its value.
    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(eventTypes.count))
        for eventType in eventTypes.sorted() { try Bundle.Value.int(eventType).write(to: &parcel) }
        try parcel.appendPresent(options)
    }
}

/// Errors reading an ``AmbientContextEventRequest``.
public enum AmbientContextEventRequestError: Error, Equatable, Sendable {

    /// An event type that is not an `Integer`, which Java's cast rejects.
    case nonIntegerEventType
}
