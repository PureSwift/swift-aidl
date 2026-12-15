import Binder

/// `android.net.RssiCurve`: how good a network is at each signal strength.
///
/// Matches `RssiCurve.writeToParcel`, unchanged from Android 11 through 16:
/// the start, bucket width and bucket count as `int32`s, the buckets as a
/// byte array, then the boost as an `int32`.
public struct RssiCurve: BinderParcelable, Hashable, Sendable {

    /// dBm.
    public var start: Int32

    /// dBm.
    public var bucketWidth: Int32

    /// The score of each bucket, where `Int8.min` is no score.
    public var rssiBuckets: [Int8]

    /// How much stronger to pretend the signal is while connected, in dBm.
    public var activeNetworkRssiBoost: Int32

    public init(start: Int32, bucketWidth: Int32, rssiBuckets: [Int8], activeNetworkRssiBoost: Int32 = 25) {
        self.start = start
        self.bucketWidth = bucketWidth
        self.rssiBuckets = rssiBuckets
        self.activeNetworkRssiBoost = activeNetworkRssiBoost
    }

    public init(from reader: inout Parcel.Reader) throws {
        start = try reader.readInt32()
        bucketWidth = try reader.readInt32()
        let count = try reader.readInt32()
        guard let buckets = try reader.readBytes(), buckets.count == count else { throw ParcelError.invalidLength(count) }
        rssiBuckets = buckets.map(Int8.init(bitPattern:))
        activeNetworkRssiBoost = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(start)
        parcel.append(bucketWidth)
        parcel.append(Int32(rssiBuckets.count))
        parcel.append(bytes: rssiBuckets.map(UInt8.init(bitPattern:)))
        parcel.append(activeNetworkRssiBoost)
    }
}
