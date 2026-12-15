import Binder

/// `android.hardware.biometrics.PromptInfo`: what a biometric prompt shows
/// and accepts. Added in Android 12.
///
/// Matches `PromptInfo.writeToParcel` for ``AndroidRelease/current``: the
/// fields in the order of the properties, with the logo behind a presence
/// marker, the content view and caller with `writeParcelable`, and the sensor
/// ids with `writeList`.
public struct PromptInfo: BinderParcelable, Equatable, Sendable {

    /// Not written before Android 15, like the next two.
    public var logoRes: Int32 = 0
    public var logoBitmap: Bitmap?
    public var logoDescription: String?
    public var title: CharSequence?
    public var usesDefaultTitle = false
    public var subtitle: CharSequence?

    /// Not written before Android 14.
    public var usesDefaultSubtitle = false
    public var description: CharSequence?

    /// Shown in place of ``description``. Not written before Android 15.
    public var contentView: PromptContentView?

    /// Shown when asking for the PIN, pattern or password, like the next two.
    public var deviceCredentialTitle: CharSequence?
    public var deviceCredentialSubtitle: CharSequence?
    public var deviceCredentialDescription: CharSequence?
    public var negativeButtonText: CharSequence?

    /// Whether to wait for a tap after a face is recognized.
    public var isConfirmationRequested = true
    public var isDeviceCredentialAllowed = false

    /// `BiometricManager.Authenticators` bits, such as `BIOMETRIC_STRONG`
    /// (`15`).
    public var authenticators: Int32 = 0
    public var disallowsBiometricsIfPolicyExists = false
    public var receivesSystemEvents = false

    /// Empty for any sensor.
    public var allowedSensorIds: [Int32] = []
    public var allowsBackgroundAuthentication = false

    /// Not written before Android 12L.
    public var ignoresEnrollmentState = false

    /// Not written before Android 13.
    public var isForLegacyFingerprintManager = false

    /// Not written before Android 15, like the next two.
    public var showsEmergencyCallButton = false
    public var usesParentProfileForDeviceCredential = false

    /// The activity that asked, when the prompt is for
    /// `ConfirmDeviceCredentialActivity`.
    public var callerForConfirmDeviceCredentialActivity: ComponentName?

    /// Not written before Android 16.
    public var confirmDeviceCredentialClassName: String?

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        if AndroidRelease.current >= .android15 {
            logoRes = try reader.readInt32()
            logoBitmap = try reader.readPresent(Bitmap.self)
            logoDescription = try reader.readString()
        }
        title = try reader.readCharSequence()
        usesDefaultTitle = try reader.readBool()
        subtitle = try reader.readCharSequence()
        if AndroidRelease.current >= .android14 { usesDefaultSubtitle = try reader.readBool() }
        description = try reader.readCharSequence()
        if AndroidRelease.current >= .android15 { contentView = try PromptContentView.readParcelable(from: &reader) }
        deviceCredentialTitle = try reader.readCharSequence()
        deviceCredentialSubtitle = try reader.readCharSequence()
        deviceCredentialDescription = try reader.readCharSequence()
        negativeButtonText = try reader.readCharSequence()
        isConfirmationRequested = try reader.readBool()
        isDeviceCredentialAllowed = try reader.readBool()
        authenticators = try reader.readInt32()
        disallowsBiometricsIfPolicyExists = try reader.readBool()
        receivesSystemEvents = try reader.readBool()
        allowedSensorIds = try Self.readSensorIds(from: &reader)
        allowsBackgroundAuthentication = try reader.readBool()
        if AndroidRelease.current >= .android12L { ignoresEnrollmentState = try reader.readBool() }
        if AndroidRelease.current >= .android13 { isForLegacyFingerprintManager = try reader.readBool() }
        if AndroidRelease.current >= .android15 {
            showsEmergencyCallButton = try reader.readBool()
            usesParentProfileForDeviceCredential = try reader.readBool()
            callerForConfirmDeviceCredentialActivity = try reader.readParcelable(ComponentName.self)
        }
        if AndroidRelease.current >= .android16 { confirmDeviceCredentialClassName = try reader.readString() }
    }

    public func write(to parcel: inout Parcel) throws {
        if AndroidRelease.current >= .android15 {
            parcel.append(logoRes)
            try parcel.appendPresent(logoBitmap)
            parcel.appendOptionalString(logoDescription)
        }
        try parcel.appendCharSequence(title)
        parcel.append(usesDefaultTitle)
        try parcel.appendCharSequence(subtitle)
        if AndroidRelease.current >= .android14 { parcel.append(usesDefaultSubtitle) }
        try parcel.appendCharSequence(description)
        if AndroidRelease.current >= .android15 { try PromptContentView.write(contentView, to: &parcel) }
        try parcel.appendCharSequence(deviceCredentialTitle)
        try parcel.appendCharSequence(deviceCredentialSubtitle)
        try parcel.appendCharSequence(deviceCredentialDescription)
        try parcel.appendCharSequence(negativeButtonText)
        parcel.append(isConfirmationRequested)
        parcel.append(isDeviceCredentialAllowed)
        parcel.append(authenticators)
        parcel.append(disallowsBiometricsIfPolicyExists)
        parcel.append(receivesSystemEvents)
        try Self.write(allowedSensorIds, to: &parcel)
        parcel.append(allowsBackgroundAuthentication)
        if AndroidRelease.current >= .android12L { parcel.append(ignoresEnrollmentState) }
        if AndroidRelease.current >= .android13 { parcel.append(isForLegacyFingerprintManager) }
        if AndroidRelease.current >= .android15 {
            parcel.append(showsEmergencyCallButton)
            parcel.append(usesParentProfileForDeviceCredential)
            try parcel.appendParcelable(callerForConfirmDeviceCredentialActivity)
        }
        if AndroidRelease.current >= .android16 { parcel.appendOptionalString(confirmDeviceCredentialClassName) }
    }

    private static func readSensorIds(from reader: inout Parcel.Reader) throws -> [Int32] {
        try reader.readArray {
            let value = try Bundle.Value(from: &$0)
            guard case let .int(id) = value else {
                throw ParcelableClassError(expected: "java.lang.Integer", actual: "\(value)")
            }
            return id
        } ?? []
    }

    private static func write(_ sensorIds: [Int32], to parcel: inout Parcel) throws {
        parcel.append(Int32(sensorIds.count))
        for id in sensorIds { try Bundle.Value.int(id).write(to: &parcel) }
    }
}
