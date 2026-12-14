import Binder

/// `android.net.NetworkKey`: identifies a network to score. Wi-Fi is the
/// only kind there is.
///
/// Matches `NetworkKey.writeToParcel`, unchanged from Android 11 through
/// 16: the type as an `int32`, then the ``WifiKey`` in place.
public enum NetworkKey: BinderParcelable, Hashable, Sendable {

    case wifi(WifiKey)

    /// `TYPE_WIFI`.
    private static let typeWifi: Int32 = 1

    public init(from reader: inout Parcel.Reader) throws {
        let type = try reader.readInt32()
        guard type == Self.typeWifi else { throw NetworkKeyError.unknownType(type) }
        self = .wifi(try WifiKey(from: &reader))
    }

    public func write(to parcel: inout Parcel) throws {
        switch self {
        case let .wifi(key):
            parcel.append(Self.typeWifi)
            try key.write(to: &parcel)
        }
    }
}

/// `android.net.WifiKey`: identifies a Wi-Fi network.
///
/// Matches `WifiKey.writeToParcel`, unchanged from Android 11 through 16:
/// the SSID, then the BSSID, as strings.
public struct WifiKey: BinderParcelable, Hashable, Sendable {

    /// The SSID, in double quotes if it is UTF-8 and in hex, after `0x`, if not.
    public var ssid: String?

    /// Such as `"01:23:45:67:89:ab"`.
    public var bssid: String?

    public init(ssid: String?, bssid: String?) {
        self.ssid = ssid
        self.bssid = bssid
    }

    public init(from reader: inout Parcel.Reader) throws {
        ssid = try reader.readString()
        bssid = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(ssid)
        parcel.appendOptionalString(bssid)
    }
}

/// Errors reading a ``NetworkKey``.
public enum NetworkKeyError: Error, Equatable, Sendable {

    /// A type other than `TYPE_WIFI`, which Java refuses too.
    case unknownType(Int32)
}
