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
        let time = AndroidRelease.current >= .android14
            ? try reader.readParcelable(UnixEpochTime.self)
            : try reader.readParcelable(TimestampedTime.self)?.time
        guard let time else { throw ParcelError.invalidLength(-1) }
        unixEpochTime = time
        debugInfo = try reader.readArray { reader in
            let value = try Bundle.Value(from: &reader)
            guard case let .string(line) = value else {
                throw ParcelableClassError(expected: "java.lang.String", actual: "\(value)")
            }
            return line
        }
    }

    public func write(to parcel: inout Parcel) throws {
        if AndroidRelease.current >= .android14 {
            try parcel.appendParcelable(unixEpochTime)
        } else {
            try parcel.appendParcelable(TimestampedTime(time: unixEpochTime))
        }
        guard let debugInfo else {
            parcel.append(Int32(-1))
            return
        }
        parcel.append(Int32(debugInfo.count))
        for line in debugInfo { try Bundle.Value.string(line).write(to: &parcel) }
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
