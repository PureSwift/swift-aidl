import Binder

/// `android.printservice.recommendation.RecommendationInfo`: a print service
/// that could be installed, and the printers it would find.
///
/// Matches `RecommendationInfo.writeToParcel`, unchanged from Android 11
/// through 16: the package name and name as `CharSequence`s, a count and each
/// printer's address with `writeBlob`, then whether the service is for many
/// vendors.
public struct RecommendationInfo: BinderParcelable, Hashable, Sendable {

    public var packageName: CharSequence?
    public var name: CharSequence?

    /// The address of each printer: 4 bytes for IPv4, or 16 for IPv6.
    public var discoveredPrinters: [[UInt8]]
    public var recommendsMultiVendorService: Bool

    public init(
        packageName: CharSequence?, name: CharSequence?, discoveredPrinters: [[UInt8]] = [], recommendsMultiVendorService: Bool = false
    ) {
        self.packageName = packageName
        self.name = name
        self.discoveredPrinters = discoveredPrinters
        self.recommendsMultiVendorService = recommendsMultiVendorService
    }

    public init(from reader: inout Parcel.Reader) throws {
        packageName = try reader.readCharSequence()
        name = try reader.readCharSequence()
        discoveredPrinters = try reader.readArray { reader in
            let address = try reader.readBlob()
            try Self.validate(address)
            return address
        } ?? []
        recommendsMultiVendorService = try reader.readInt32() != 0
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendCharSequence(packageName)
        try parcel.appendCharSequence(name)
        parcel.append(Int32(discoveredPrinters.count))
        for address in discoveredPrinters {
            try Self.validate(address)
            parcel.appendBlob(address)
        }
        parcel.append(Int32(recommendsMultiVendorService ? 1 : 0))
    }

    /// `InetAddress.getByAddress` refuses any other length.
    private static func validate(_ address: [UInt8]) throws {
        guard address.count == 4 || address.count == 16 else { throw ParcelError.invalidLength(Int32(address.count)) }
    }
}
