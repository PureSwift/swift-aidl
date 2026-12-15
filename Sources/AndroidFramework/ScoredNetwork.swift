import Binder

/// `android.net.ScoredNetwork`: a network and how good it is.
///
/// Matches `ScoredNetwork.writeToParcel`, unchanged from Android 11 through
/// 16: the ``NetworkKey`` in place, the ``RssiCurve`` in place behind whether
/// there is one, whether the network is metered, then the attributes as a
/// ``Bundle``.
public struct ScoredNetwork: BinderParcelable, Equatable, Sendable {

    public var networkKey: NetworkKey

    /// Nil when the network has no score and should not be used.
    public var rssiCurve: RssiCurve?
    public var isMetered: Bool
    public var attributes: Bundle?

    public init(networkKey: NetworkKey, rssiCurve: RssiCurve?, isMetered: Bool = false, attributes: Bundle? = nil) {
        self.networkKey = networkKey
        self.rssiCurve = rssiCurve
        self.isMetered = isMetered
        self.attributes = attributes
    }

    public init(from reader: inout Parcel.Reader) throws {
        networkKey = try NetworkKey(from: &reader)
        rssiCurve = try reader.readPresent(RssiCurve.self)
        isMetered = try reader.readInt32() != 0
        attributes = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        try networkKey.write(to: &parcel)
        try parcel.appendPresent(rssiCurve)
        parcel.append(Int32(isMetered ? 1 : 0))
        try parcel.appendBundle(attributes)
    }
}
