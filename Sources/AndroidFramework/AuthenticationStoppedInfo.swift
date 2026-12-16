import Binder

/// `android.hardware.biometrics.events.AuthenticationStoppedInfo`: biometric
/// authentication stopped.
///
/// Matches `AuthenticationStoppedInfo.writeToParcel`, unchanged from Android
/// 15, which added it, through 16.
public struct AuthenticationStoppedInfo: BinderParcelable, Hashable, Sendable {

    /// Java does not allow nil.
    public var biometricSourceType: BiometricSourceType?

    /// `BiometricRequestConstants.REASON_*`.
    public var requestReason: Int32

    public init(biometricSourceType: BiometricSourceType?, requestReason: Int32) {
        self.biometricSourceType = biometricSourceType
        self.requestReason = requestReason
    }

    public init(from reader: inout Parcel.Reader) throws {
        biometricSourceType = try reader.readPresent(BiometricSourceType.self)
        requestReason = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(biometricSourceType)
        parcel.append(requestReason)
    }
}
