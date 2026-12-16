import Binder

/// `android.net.wifi.hotspot2.OsuProvider`: a provider to sign up with for
/// Passpoint.
///
/// Matches `OsuProvider.writeToParcel`, unchanged from Android 11 through 16.
public struct OsuProvider: BinderParcelable, Hashable, Sendable {

    /// The network to sign up on.
    public var ssid: WifiSsid?

    public var serviceDescription: String?
    public var serverUri: Uri?
    public var networkAccessIdentifier: String?

    /// `METHOD_OMA_DM` (`0`) and `METHOD_SOAP_XML_SPP` (`1`).
    public var methods: [Int32] = []

    /// By language.
    public var friendlyNames: [String: String]?

    public init(ssid: WifiSsid?, friendlyNames: [String: String]?) {
        self.ssid = ssid
        self.friendlyNames = friendlyNames
    }

    public init(from reader: inout Parcel.Reader) throws {
        ssid = try reader.readParcelable(WifiSsid.self)
        serviceDescription = try reader.readString()
        serverUri = try reader.readParcelableUri()
        networkAccessIdentifier = try reader.readString()
        methods = try Self.readMethods(from: &reader)
        friendlyNames = try reader.readNames(key: "friendlyNameMap")
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(ssid)
        parcel.appendOptionalString(serviceDescription)
        try parcel.appendParcelableUri(serverUri)
        parcel.appendOptionalString(networkAccessIdentifier)
        try Self.write(methods, to: &parcel)
        try parcel.appendNames(friendlyNames, key: "friendlyNameMap")
    }

    /// `writeList` of integers.
    private static func write(_ methods: [Int32], to parcel: inout Parcel) throws {
        parcel.append(Int32(methods.count))
        for method in methods { try Bundle.Value.int(method).write(to: &parcel) }
    }

    private static func readMethods(from reader: inout Parcel.Reader) throws -> [Int32] {
        try reader.readArray { try Bundle.Value(from: &$0) }?.compactMap { value in
            guard case let .int(method) = value else {
                throw ParcelableClassError(expected: "java.lang.Integer", actual: "\(value)")
            }
            return method
        } ?? []
    }
}
