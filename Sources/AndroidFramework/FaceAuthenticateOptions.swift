import Binder

/// `android.hardware.face.FaceAuthenticateOptions`: why and for whom a face
/// authentication runs. Added in Android 14.
///
/// Matches `FaceAuthenticateOptions.writeToParcel`: a flags `int32`
/// (Android 14 and 15 write it with `writeByte`, which takes the same four
/// bytes), the user id, sensor id, display state, authenticate reason and
/// wake reason as `int32`s, the package name as a string, then the
/// attribution tag as a string when flag `0x40` is set. From Android 16,
/// flag `0x80` marks mandatory biometrics.
public struct FaceAuthenticateOptions: BinderParcelable, Hashable, Sendable {

    public var userId: Int32
    public var sensorId: Int32

    /// `AuthenticateOptions.DISPLAY_STATE_*`, such as `DISPLAY_STATE_LOCKSCREEN`
    /// (`1`).
    public var displayState: Int32

    /// `AUTHENTICATE_REASON_*`, such as `AUTHENTICATE_REASON_STARTED_WAKING_UP`
    /// (`1`).
    public var authenticateReason: Int32

    /// `PowerManager.WAKE_REASON_*`.
    public var wakeReason: Int32
    public var opPackageName: String?
    public var attributionTag: String?

    /// Not written before Android 16.
    public var isMandatoryBiometrics: Bool

    public init(
        userId: Int32 = 0, sensorId: Int32 = -1, displayState: Int32 = 0, authenticateReason: Int32 = 0,
        wakeReason: Int32 = 0, opPackageName: String? = "", attributionTag: String? = nil,
        isMandatoryBiometrics: Bool = false
    ) {
        self.userId = userId
        self.sensorId = sensorId
        self.displayState = displayState
        self.authenticateReason = authenticateReason
        self.wakeReason = wakeReason
        self.opPackageName = opPackageName
        self.attributionTag = attributionTag
        self.isMandatoryBiometrics = isMandatoryBiometrics
    }

    public init(from reader: inout Parcel.Reader) throws {
        let flags = try reader.readInt32()
        isMandatoryBiometrics = AndroidRelease.current >= .android16 && flags & 0x80 != 0
        userId = try reader.readInt32()
        sensorId = try reader.readInt32()
        displayState = try reader.readInt32()
        authenticateReason = try reader.readInt32()
        wakeReason = try reader.readInt32()
        opPackageName = try reader.readString()
        attributionTag = flags & 0x40 != 0 ? try reader.readString() : nil
    }

    public func write(to parcel: inout Parcel) throws {
        var flags: Int32 = attributionTag != nil ? 0x40 : 0
        if isMandatoryBiometrics, AndroidRelease.current >= .android16 { flags |= 0x80 }
        parcel.append(flags)
        for value in [userId, sensorId, displayState, authenticateReason, wakeReason] { parcel.append(value) }
        parcel.appendOptionalString(opPackageName)
        if let attributionTag { parcel.append(attributionTag) }
    }
}
