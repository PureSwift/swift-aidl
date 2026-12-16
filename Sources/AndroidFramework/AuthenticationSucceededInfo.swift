import Binder

/// `android.hardware.biometrics.events.AuthenticationSucceededInfo`: a
/// biometric was read, and is the user's.
///
/// Matches `AuthenticationSucceededInfo.writeToParcel`, unchanged from Android
/// 15, which added it, through 16: a byte that says whether the biometric is
/// strong, the sensor, the reason, then the user.
public struct AuthenticationSucceededInfo: BinderParcelable, Hashable, Sendable {

    /// Java does not allow nil.
    public var biometricSourceType: BiometricSourceType?

    /// `BiometricRequestConstants.REASON_*`.
    public var requestReason: Int32

    /// Whether it is of class 3, which can unlock keys.
    public var isStrongBiometric: Bool
    public var userId: Int32

    public init(
        biometricSourceType: BiometricSourceType?, requestReason: Int32, isStrongBiometric: Bool, userId: Int32
    ) {
        self.biometricSourceType = biometricSourceType
        self.requestReason = requestReason
        self.isStrongBiometric = isStrongBiometric
        self.userId = userId
    }

    public init(from reader: inout Parcel.Reader) throws {
        isStrongBiometric = try reader.readInt32() & 0x4 != 0
        biometricSourceType = try reader.readPresent(BiometricSourceType.self)
        requestReason = try reader.readInt32()
        userId = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(isStrongBiometric ? Int32(0x4) : 0)
        try parcel.appendPresent(biometricSourceType)
        parcel.append(requestReason)
        parcel.append(userId)
    }
}
