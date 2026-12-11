import Binder

/// `android.net.wifi.WifiEnterpriseConfig`: the EAP settings of an
/// enterprise Wi-Fi network.
///
/// Matches `WifiEnterpriseConfig.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Changes |
/// |---|---|
/// | 11 | the fields as a count and key-value strings, EAP and phase 2 methods, CA certificates, client private key, client certificate chain, whether the app installed the key and the CA, OCSP |
/// | 12 | adds the KeyChain alias, after the certificate chain |
/// | 13 | adds trust on first use, and approval without a CA certificate |
/// | 14 | the fields become a `Bundle` of strings; adds the minimum TLS version |
/// | 15 | adds the trust on first use dialog and connection states |
///
/// Certificates are DER-encoded X.509, as `ParcelUtil.writeCertificates`
/// writes them: a count, `0` for none, then each as a byte array.
public struct WifiEnterpriseConfig: BinderParcelable, Hashable, Sendable {

    /// A private key, as `ParcelUtil.writePrivateKey` writes one: the
    /// algorithm, then the PKCS #8 encoding as a byte array.
    public struct PrivateKey: Hashable, Sendable {
        public var algorithm: String
        public var encoded: [UInt8]

        public init(algorithm: String, encoded: [UInt8]) {
            self.algorithm = algorithm
            self.encoded = encoded
        }
    }

    /// The string fields, such as `identity` and `password`, by key. Java
    /// drops keys or values that are null, and since Android 14 values that
    /// are not strings, as this does.
    public var fields: [String: String] = [:]

    /// `Eap.*`, `-1` for none.
    public var eapMethod: Int32 = -1

    /// `Phase2.*`.
    public var phase2Method: Int32 = 0
    public var caCertificates: [[UInt8]] = []
    public var clientPrivateKey: PrivateKey?
    public var clientCertificateChain: [[UInt8]] = []

    /// Android 12 added it.
    public var keyChainAlias: String?
    public var isAppInstalledDeviceKeyAndCertificate: Bool = false
    public var isAppInstalledCaCertificate: Bool = false

    /// `OCSP_*`.
    public var ocsp: Int32 = 0

    /// Android 13 added it, as it did the next.
    public var isTrustOnFirstUseEnabled: Bool = false
    public var userApprovesNoCaCertificate: Bool = false

    /// `TLS_V1_*`. Android 14 added it.
    public var minimumTlsVersion: Int32 = 0

    /// Android 15 added it, as it did the next.
    public var tofuDialogState: Int32 = 0
    public var tofuConnectionState: Int32 = 0

    public init(eapMethod: Int32 = -1, phase2Method: Int32 = 0, fields: [String: String] = [:]) {
        self.eapMethod = eapMethod
        self.phase2Method = phase2Method
        self.fields = fields
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        if release >= .android14 {
            for (key, value) in try reader.readBundle()?.values ?? [:] {
                if case let .string(string) = value { fields[key] = string }
            }
        } else {
            for _ in 0 ..< max(try reader.readInt32(), 0) {
                let key = try reader.readString()
                let value = try reader.readString()
                if let key, let value { fields[key] = value }
            }
        }
        eapMethod = try reader.readInt32()
        phase2Method = try reader.readInt32()
        caCertificates = try Self.readCertificates(&reader)
        if let algorithm = try reader.readString() {
            clientPrivateKey = PrivateKey(algorithm: algorithm, encoded: try reader.readBytes() ?? [])
        }
        clientCertificateChain = try Self.readCertificates(&reader)
        if release >= .android12 { keyChainAlias = try reader.readString() }
        isAppInstalledDeviceKeyAndCertificate = try reader.readBool()
        isAppInstalledCaCertificate = try reader.readBool()
        ocsp = try reader.readInt32()
        guard release >= .android13 else { return }
        isTrustOnFirstUseEnabled = try reader.readBool()
        userApprovesNoCaCertificate = try reader.readBool()
        guard release >= .android14 else { return }
        minimumTlsVersion = try reader.readInt32()
        guard release >= .android15 else { return }
        tofuDialogState = try reader.readInt32()
        tofuConnectionState = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        if release >= .android14 {
            try parcel.appendBundle(Bundle(fields.mapValues { .string($0) }))
        } else {
            // A `HashMap`, written here sorted by key.
            parcel.append(Int32(fields.count))
            for (key, value) in fields.sorted(by: { $0.key < $1.key }) {
                parcel.append(key)
                parcel.append(value)
            }
        }
        parcel.append(eapMethod)
        parcel.append(phase2Method)
        Self.writeCertificates(caCertificates, to: &parcel)
        if let clientPrivateKey {
            parcel.append(clientPrivateKey.algorithm)
            parcel.append(bytes: clientPrivateKey.encoded)
        } else {
            parcel.appendNullString()
        }
        Self.writeCertificates(clientCertificateChain, to: &parcel)
        if release >= .android12 { parcel.appendOptionalString(keyChainAlias) }
        parcel.append(isAppInstalledDeviceKeyAndCertificate)
        parcel.append(isAppInstalledCaCertificate)
        parcel.append(ocsp)
        guard release >= .android13 else { return }
        parcel.append(isTrustOnFirstUseEnabled)
        parcel.append(userApprovesNoCaCertificate)
        guard release >= .android14 else { return }
        parcel.append(minimumTlsVersion)
        guard release >= .android15 else { return }
        parcel.append(tofuDialogState)
        parcel.append(tofuConnectionState)
    }

    private static func writeCertificates(_ certificates: [[UInt8]], to parcel: inout Parcel) {
        parcel.append(Int32(certificates.count))
        for certificate in certificates { parcel.append(bytes: certificate) }
    }

    /// Null certificates, which Java keeps, are dropped.
    private static func readCertificates(_ reader: inout Parcel.Reader) throws -> [[UInt8]] {
        var certificates: [[UInt8]] = []
        for _ in 0 ..< max(try reader.readInt32(), 0) {
            if let certificate = try reader.readBytes() { certificates.append(certificate) }
        }
        return certificates
    }
}
