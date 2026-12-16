import Binder

/// `android.hardware.biometrics.events.AuthenticationHelpInfo`: the
/// user can do something for the sensor to read them better.
///
/// Matches `AuthenticationHelpInfo.writeToParcel`, unchanged from Android 15,
/// which added it, through 16: a byte that says whether there is a message,
/// the sensor, the reason, the message if there is one, then the code.
public struct AuthenticationHelpInfo: BinderParcelable, Hashable, Sendable {

    /// Java does not allow nil.
    public var biometricSourceType: BiometricSourceType?

    /// `BiometricRequestConstants.REASON_*`.
    public var requestReason: Int32

    /// What to tell the user.
    public var helpString: String?

    /// Such as `BiometricFaceConstants.FACE_ACQUIRED_*` or
    /// `BiometricFingerprintConstants.FINGERPRINT_ACQUIRED_*`.
    public var helpCode: Int32

    public init(
        biometricSourceType: BiometricSourceType?, requestReason: Int32, helpString: String? = nil, helpCode: Int32
    ) {
        self.biometricSourceType = biometricSourceType
        self.requestReason = requestReason
        self.helpString = helpString
        self.helpCode = helpCode
    }

    public init(from reader: inout Parcel.Reader) throws {
        let flags = try reader.readInt32()
        biometricSourceType = try reader.readPresent(BiometricSourceType.self)
        requestReason = try reader.readInt32()
        helpString = flags & 0x4 == 0 ? nil : try reader.readString()
        helpCode = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(helpString == nil ? Int32(0) : 0x4)
        try parcel.appendPresent(biometricSourceType)
        parcel.append(requestReason)
        if let helpString { parcel.append(helpString) }
        parcel.append(helpCode)
    }
}
