import Binder

/// `android.content.pm.Checksum`: a checksum of an APK.
///
/// Matches `Checksum.writeToParcel`, unchanged from Android 12, which added
/// it, through 16.
public struct Checksum: BinderParcelable, Hashable, Sendable {

    /// `TYPE_*`, such as `TYPE_WHOLE_SHA256` (`8`).
    public var type: Int32

    public var value: [UInt8]

    public init(type: Int32, value: [UInt8]) {
        self.type = type
        self.value = value
    }

    public init(from reader: inout Parcel.Reader) throws {
        type = try reader.readInt32()
        // Java fails on null.
        guard let value = try reader.readBytes() else { throw ParcelError.invalidLength(-1) }
        self.value = value
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(type)
        parcel.append(bytes: value)
    }
}

/// `android.content.pm.ApkChecksum`: a ``Checksum``, the APK it is of, and who
/// made it.
///
/// Matches `ApkChecksum.writeToParcel`, unchanged from Android 12, which added
/// it, through 16: a bit for each optional field that is present, then those
/// and the checksum.
public struct ApkChecksum: BinderParcelable, Hashable, Sendable {

    /// The split, or `nil` for the base APK.
    public var splitName: String?

    public var checksum: Checksum

    /// The installer that gave the checksum, or `nil` if the system made it.
    public var installerPackageName: String?

    /// The installer's certificate, encoded as DER.
    public var installerCertificate: [UInt8]?

    public init(
        splitName: String? = nil, checksum: Checksum, installerPackageName: String? = nil,
        installerCertificate: [UInt8]? = nil
    ) {
        self.splitName = splitName
        self.checksum = checksum
        self.installerPackageName = installerPackageName
        self.installerCertificate = installerCertificate
    }

    public init(from reader: inout Parcel.Reader) throws {
        let bits = try reader.readInt32()
        splitName = bits & 0x1 == 0 ? nil : try reader.readString()
        // Java fails on null.
        guard let checksum = try reader.readPresent(Checksum.self) else { throw ParcelError.invalidLength(0) }
        self.checksum = checksum
        installerPackageName = bits & 0x4 == 0 ? nil : try reader.readString()
        installerCertificate = bits & 0x8 == 0 ? nil : try reader.readBytes()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(
            Int32((splitName == nil ? 0 : 0x1) | (installerPackageName == nil ? 0 : 0x4)
                | (installerCertificate == nil ? 0 : 0x8))
        )
        if let splitName { parcel.append(splitName) }
        try parcel.appendPresent(checksum)
        if let installerPackageName { parcel.append(installerPackageName) }
        if let installerCertificate { parcel.append(bytes: installerCertificate) }
    }
}
