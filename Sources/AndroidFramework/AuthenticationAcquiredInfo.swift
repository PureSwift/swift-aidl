import Binder

/// `android.hardware.biometrics.events.AuthenticationAcquiredInfo`: a
/// biometric sensor got an image, good or bad.
///
/// Matches `AuthenticationAcquiredInfo.writeToParcel`, unchanged from Android
/// 15, which added it, through 16.
public struct AuthenticationAcquiredInfo: BinderParcelable, Hashable, Sendable {

    /// Java does not allow nil.
    public var biometricSourceType: BiometricSourceType?

    /// `BiometricRequestConstants.REASON_*`.
    public var requestReason: Int32

    /// `BiometricFaceConstants.FACE_ACQUIRED_*` or
    /// `BiometricFingerprintConstants.FINGERPRINT_ACQUIRED_*`.
    public var acquiredInfo: Int32

    public init(biometricSourceType: BiometricSourceType?, requestReason: Int32, acquiredInfo: Int32) {
        self.biometricSourceType = biometricSourceType
        self.requestReason = requestReason
        self.acquiredInfo = acquiredInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        biometricSourceType = try reader.readPresent(BiometricSourceType.self)
        requestReason = try reader.readInt32()
        acquiredInfo = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(biometricSourceType)
        parcel.append(requestReason)
        parcel.append(acquiredInfo)
    }
}
