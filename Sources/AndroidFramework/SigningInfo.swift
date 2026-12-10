import Binder

/// `android.content.pm.Signature`: a signing certificate, as its encoded
/// bytes.
///
/// Matches `Signature.writeToParcel`: a byte array.
public struct Signature: BinderParcelable, Hashable, Sendable {

    /// The certificate's DER encoding.
    public var bytes: [UInt8]

    public init(_ bytes: [UInt8]) {
        self.bytes = bytes
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let bytes = try reader.readBytes() else { throw ParcelError.invalidLength(-1) }
        self.bytes = bytes
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(bytes: bytes)
    }
}

/// `android.content.pm.SigningInfo`: the certificates a package is signed
/// with, and those it was signed with before a key rotation.
///
/// Matches `SigningInfo.writeToParcel`, which writes its `SigningDetails`:
/// whether they are unknown, as a boolean, and otherwise the signatures, the
/// signature scheme version, the public keys (as `writeValue` values in an
/// `ArraySet`) and the past signing certificates.
public struct SigningInfo: BinderParcelable, Equatable, Sendable {

    /// The signing details, or `nil` when unknown.
    public var details: Details?

    public init(_ details: Details? = nil) {
        self.details = details
    }

    /// `SigningDetails`.
    public struct Details: Equatable, Sendable {

        /// The current signing certificates.
        public var signatures: [Signature]?

        /// `SignatureSchemeVersion`: `1` for JAR, `2`, `3` or `4` for the
        /// APK signature schemes.
        public var signatureSchemeVersion: Int32

        /// The public keys, which Java writes as serialized objects; kept as
        /// they arrived.
        public var publicKeys: [Bundle.Value]?

        /// The certificate lineage, oldest first, when the key was rotated.
        public var pastSigningCertificates: [Signature]?

        public init(
            signatures: [Signature]?, signatureSchemeVersion: Int32,
            publicKeys: [Bundle.Value]? = nil, pastSigningCertificates: [Signature]? = nil
        ) {
            self.signatures = signatures
            self.signatureSchemeVersion = signatureSchemeVersion
            self.publicKeys = publicKeys
            self.pastSigningCertificates = pastSigningCertificates
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard try !reader.readBool() else {
            self.init()
            return
        }
        self.init(Details(
            signatures: try reader.readTypedArray(Signature.self),
            signatureSchemeVersion: try reader.readInt32(),
            publicKeys: try reader.readArray { try Bundle.Value(from: &$0) },
            pastSigningCertificates: try reader.readTypedArray(Signature.self)
        ))
    }

    public func write(to parcel: inout Parcel) throws {
        guard let details else {
            parcel.append(true)
            return
        }
        parcel.append(false)
        try parcel.appendTypedArray(details.signatures)
        parcel.append(details.signatureSchemeVersion)
        if let publicKeys = details.publicKeys {
            parcel.append(Int32(publicKeys.count))
            for key in publicKeys { try key.write(to: &parcel) }
        } else {
            parcel.append(Int32(-1))
        }
        try parcel.appendTypedArray(details.pastSigningCertificates)
    }
}
