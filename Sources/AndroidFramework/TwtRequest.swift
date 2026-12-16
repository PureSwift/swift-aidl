import Binder

/// `android.net.wifi.twt.TwtRequest`: when to wake up for Wi-Fi traffic.
///
/// Read as `TwtRequest` reads it, unchanged from Android 15, which added it,
/// through 16. Java's `writeToParcel` writes the least interval a second time
/// in place of the greatest one, so a request from Java reads with the two the
/// same. This writes the greatest one, which Java reads.
public struct TwtRequest: BinderParcelable, Hashable, Sendable {

    public var minWakeDurationMicros: Int32
    public var maxWakeDurationMicros: Int32
    public var minWakeIntervalMicros: Int64
    public var maxWakeIntervalMicros: Int64

    /// Of a Wi-Fi 7 multi-link connection, or `-1`.
    public var linkId: Int32

    public init(
        minWakeDurationMicros: Int32, maxWakeDurationMicros: Int32, minWakeIntervalMicros: Int64,
        maxWakeIntervalMicros: Int64, linkId: Int32 = -1
    ) {
        self.minWakeDurationMicros = minWakeDurationMicros
        self.maxWakeDurationMicros = maxWakeDurationMicros
        self.minWakeIntervalMicros = minWakeIntervalMicros
        self.maxWakeIntervalMicros = maxWakeIntervalMicros
        self.linkId = linkId
    }

    public init(from reader: inout Parcel.Reader) throws {
        minWakeDurationMicros = try reader.readInt32()
        maxWakeDurationMicros = try reader.readInt32()
        minWakeIntervalMicros = try reader.readInt64()
        maxWakeIntervalMicros = try reader.readInt64()
        linkId = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(minWakeDurationMicros)
        parcel.append(maxWakeDurationMicros)
        parcel.append(minWakeIntervalMicros)
        parcel.append(maxWakeIntervalMicros)
        parcel.append(linkId)
    }
}
