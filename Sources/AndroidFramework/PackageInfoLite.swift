import Binder

/// `android.content.pm.PackageInfoLite`: the little about a package that is
/// needed to start installing it.
///
/// Matches `PackageInfoLite.writeToParcel`, unchanged from Android 11 through
/// 16. The verifiers' count is written twice, or once as `0` for none.
public struct PackageInfoLite: BinderParcelable, Hashable, Sendable {

    public var packageName: String?
    public var splitNames: [String?]?

    /// The low and high halves of the long version code.
    public var versionCode: Int32 = 0
    public var versionCodeMajor: Int32 = 0

    public var baseRevisionCode: Int32 = 0

    /// For each of ``splitNames``.
    public var splitRevisionCodes: [Int32]?

    /// `InstallLocationUtils.RECOMMEND_*`.
    public var recommendedInstallLocation: Int32 = 0

    /// `PackageInfo.INSTALL_LOCATION_*`.
    public var installLocation: Int32 = 0

    /// Runs as 32-bit and 64-bit.
    public var isMultiArch = false

    public var isDebuggable = false

    /// The verifiers that the package asks for.
    public var verifiers: [VerifierInfo] = []

    public init(packageName: String?) {
        self.packageName = packageName
    }

    public init(from reader: inout Parcel.Reader) throws {
        packageName = try reader.readString()
        splitNames = try reader.readStringArray()
        versionCode = try reader.readInt32()
        versionCodeMajor = try reader.readInt32()
        baseRevisionCode = try reader.readInt32()
        splitRevisionCodes = try reader.readInt32Array()
        recommendedInstallLocation = try reader.readInt32()
        installLocation = try reader.readInt32()
        isMultiArch = try reader.readBool()
        isDebuggable = try reader.readBool()
        let count = try reader.readInt32()
        guard count != 0 else { return }
        verifiers = try reader.readTypedArray(VerifierInfo.self) ?? []
        // Java throws when the array is not of the size before it.
        guard verifiers.count == Int(count) else { throw ParcelError.invalidLength(count) }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(packageName)
        parcel.appendStringArray(splitNames)
        parcel.append(versionCode)
        parcel.append(versionCodeMajor)
        parcel.append(baseRevisionCode)
        parcel.appendInt32Array(splitRevisionCodes)
        parcel.append(recommendedInstallLocation)
        parcel.append(installLocation)
        parcel.append(isMultiArch)
        parcel.append(isDebuggable)
        parcel.append(Int32(verifiers.count))
        if !verifiers.isEmpty { try parcel.appendTypedArray(verifiers) }
    }
}

/// `android.content.pm.VerifierInfo`: a verifier that a package asks for.
///
/// Matches `VerifierInfo.writeToParcel`, unchanged from Android 11 through 16:
/// the package and its key with `writeSerializable`.
public struct VerifierInfo: BinderParcelable, Hashable, Sendable {

    public var packageName: String?

    public var publicKey: SerializedKey?

    /// A `java.security.PublicKey` as Java serializes it. This keeps the bytes
    /// as they are, since what is in them depends on the class.
    public struct SerializedKey: Hashable, Sendable {

        /// The Java class, such as `com.android.org.conscrypt.OpenSSLRSAPublicKey`.
        public var className: String

        /// What `ObjectOutputStream` wrote.
        public var bytes: [UInt8]

        public init(className: String, bytes: [UInt8]) {
            self.className = className
            self.bytes = bytes
        }
    }

    public init(packageName: String, publicKey: SerializedKey) {
        self.packageName = packageName
        self.publicKey = publicKey
    }

    public init(from reader: inout Parcel.Reader) throws {
        packageName = try reader.readString()
        if let className = try reader.readString() {
            publicKey = SerializedKey(className: className, bytes: try reader.readBytes() ?? [])
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(packageName)
        parcel.appendOptionalString(publicKey?.className)
        if let publicKey { parcel.append(bytes: publicKey.bytes) }
    }
}
