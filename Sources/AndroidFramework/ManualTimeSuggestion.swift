import Binder

/// `android.app.timedetector.ManualTimeSuggestion`: a time the user entered.
///
/// Matches `ManualTimeSuggestion.writeToParcel` for
/// ``AndroidRelease/current``: the time as `writeParcelable` writes a
/// ``UnixEpochTime``, or, before Android 14, a `TimestampedValue<Long>`, then
/// the debug info with `writeList`.
public struct ManualTimeSuggestion: BinderParcelable, Hashable, Sendable {

    public var unixEpochTime: UnixEpochTime

    /// Where the suggestion came from, for logs.
    public var debugInfo: [String]?

    public init(unixEpochTime: UnixEpochTime, debugInfo: [String]? = nil) {
        self.unixEpochTime = unixEpochTime
        self.debugInfo = debugInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let time = try reader.readUnixEpochTime() else { throw ParcelError.invalidLength(-1) }
        unixEpochTime = time
        debugInfo = try reader.readStringValueList()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendUnixEpochTime(unixEpochTime)
        try parcel.appendStringValueList(debugInfo)
    }
}

/// `android.os.TimestampedValue<Long>`: the reference time as an `int64`, then
/// the value with `writeValue`.
private struct TimestampedTime: JavaParcelable {

    static var javaClassName: String { "android.os.TimestampedValue" }

    var time: UnixEpochTime

    init(time: UnixEpochTime) { self.time = time }

    init(from reader: inout Parcel.Reader) throws {
        let elapsedRealtimeMillis = try reader.readInt64()
        let value = try Bundle.Value(from: &reader)
        guard case let .long(unixEpochTimeMillis) = value else {
            throw ParcelableClassError(expected: "java.lang.Long", actual: "\(value)")
        }
        time = UnixEpochTime(elapsedRealtimeMillis: elapsedRealtimeMillis, unixEpochTimeMillis: unixEpochTimeMillis)
    }

    func write(to parcel: inout Parcel) throws {
        parcel.append(time.elapsedRealtimeMillis)
        try Bundle.Value.long(time.unixEpochTimeMillis).write(to: &parcel)
    }
}

extension Parcel {

    /// `writeParcelable` of a `UnixEpochTime`, or, before Android 14, of a
    /// `TimestampedValue<Long>`.
    mutating func appendUnixEpochTime(_ time: UnixEpochTime?) throws {
        if AndroidRelease.current >= .android14 {
            try appendParcelable(time)
        } else {
            try appendParcelable(time.map { TimestampedTime(time: $0) })
        }
    }
}

extension Parcel.Reader {

    /// What ``Parcel/appendUnixEpochTime(_:)`` writes.
    mutating func readUnixEpochTime() throws -> UnixEpochTime? {
        AndroidRelease.current >= .android14
            ? try readParcelable(UnixEpochTime.self)
            : try readParcelable(TimestampedTime.self)?.time
    }
}
