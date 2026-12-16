import Binder

/// `android.hardware.biometrics.events.AuthenticationFailedInfo`: a biometric
/// was read, and is not the user's.
///
/// Matches `AuthenticationFailedInfo.writeToParcel`, unchanged from Android
/// 15, which added it, through 16.
public struct AuthenticationFailedInfo: BinderParcelable, Hashable, Sendable {

    /// Java does not allow nil.
    public var biometricSourceType: BiometricSourceType?

    /// `BiometricRequestConstants.REASON_*`.
    public var requestReason: Int32

    public var userId: Int32

    public init(biometricSourceType: BiometricSourceType?, requestReason: Int32, userId: Int32) {
        self.biometricSourceType = biometricSourceType
        self.requestReason = requestReason
        self.userId = userId
    }

    public init(from reader: inout Parcel.Reader) throws {
        biometricSourceType = try reader.readPresent(BiometricSourceType.self)
        requestReason = try reader.readInt32()
        userId = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(biometricSourceType)
        parcel.append(requestReason)
        parcel.append(userId)
    }
}
