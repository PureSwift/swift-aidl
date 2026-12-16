import Binder

/// `android.hardware.biometrics.events.AuthenticationErrorInfo`: biometric
/// authentication stopped for an error.
///
/// Matches `AuthenticationErrorInfo.writeToParcel`, unchanged from Android 15,
/// which added it, through 16: a byte that says whether there is a message,
/// the sensor, the reason, the message if there is one, then the code.
public struct AuthenticationErrorInfo: BinderParcelable, Hashable, Sendable {

    /// Java does not allow nil.
    public var biometricSourceType: BiometricSourceType?

    /// `BiometricRequestConstants.REASON_*`.
    public var requestReason: Int32

    /// What to tell the user.
    public var errString: String?

    /// `BiometricFaceConstants.FACE_ERROR_*` or
    /// `BiometricFingerprintConstants.FINGERPRINT_ERROR_*`.
    public var errCode: Int32

    public init(
        biometricSourceType: BiometricSourceType?, requestReason: Int32, errString: String? = nil, errCode: Int32
    ) {
        self.biometricSourceType = biometricSourceType
        self.requestReason = requestReason
        self.errString = errString
        self.errCode = errCode
    }

    public init(from reader: inout Parcel.Reader) throws {
        let flags = try reader.readInt32()
        biometricSourceType = try reader.readPresent(BiometricSourceType.self)
        requestReason = try reader.readInt32()
        errString = flags & 0x4 == 0 ? nil : try reader.readString()
        errCode = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(errString == nil ? Int32(0) : 0x4)
        try parcel.appendPresent(biometricSourceType)
        parcel.append(requestReason)
        if let errString { parcel.append(errString) }
        parcel.append(errCode)
    }
}
