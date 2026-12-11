import Binder

/// `android.net.ProxyInfo`: an HTTP proxy, either a host and port or a PAC
/// file.
///
/// Matches `ProxyInfo.writeToParcel`, unchanged from Android 11 through 16. A
/// PAC proxy is written as a marker, the PAC file URL and the port, and
/// nothing else, so only ``pacFileUrl`` and ``port`` survive for one. Any other
/// proxy is written as a marker, a marker and the host and port when there is
/// a host, the exclusion list, then the parsed exclusion list.
public struct ProxyInfo: BinderParcelable, Hashable, Sendable {

    public var host: String?
    public var port: Int32

    /// The excluded hosts, comma-separated.
    public var exclusionList: String?
    public var parsedExclusionList: [String?]?

    /// The PAC file, for a PAC proxy.
    public var pacFileUrl: Uri?

    public init(host: String?, port: Int32, exclusionList: String? = nil, parsedExclusionList: [String?]? = nil) {
        self.host = host
        self.port = port
        self.exclusionList = exclusionList
        self.parsedExclusionList = parsedExclusionList
    }

    /// A PAC proxy.
    public init(pacFileUrl: Uri, port: Int32 = -1) {
        self.init(host: nil, port: port)
        self.pacFileUrl = pacFileUrl
    }

    public init(from reader: inout Parcel.Reader) throws {
        if try reader.readInt32() != 0 {
            self.init(pacFileUrl: try Uri(from: &reader), port: try reader.readInt32())
            return
        }
        if try reader.readInt32() != 0 {
            self.init(host: try reader.readString(), port: try reader.readInt32())
        } else {
            self.init(host: nil, port: 0)
        }
        exclusionList = try reader.readString()
        parsedExclusionList = try reader.readStringArray()
    }

    public func write(to parcel: inout Parcel) throws {
        if let pacFileUrl {
            parcel.append(Int32(1))
            try pacFileUrl.write(to: &parcel)
            parcel.append(port)
            return
        }
        parcel.append(Int32(0))
        if let host {
            parcel.append(Int32(1))
            parcel.append(host)
            parcel.append(port)
        } else {
            parcel.append(Int32(0))
        }
        parcel.appendOptionalString(exclusionList)
        parcel.appendStringArray(parsedExclusionList)
    }
}
