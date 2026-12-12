import Binder

/// `android.hardware.biometrics.SensorPropertiesInternal`: what a biometric
/// sensor can do. Android 12 added it.
///
/// Matches `SensorPropertiesInternal.writeToParcel`, unchanged from Android 12
/// through 16: the sensor ID, strength and enrollment limit, the components
/// as a `writeList` of ``ComponentInfoInternal``s, then how resetting the
/// lockout is authorized.
public struct SensorPropertiesInternal: BinderParcelable, Hashable, Sendable {

    public var sensorId: Int32

    /// `SensorProperties.STRENGTH_*`: `0` convenience, `1` weak, `2` strong.
    public var sensorStrength: Int32
    public var maxEnrollmentsPerUser: Int32
    public var componentInfo: [ComponentInfoInternal]
    public var resetLockoutRequiresHardwareAuthToken: Bool
    public var resetLockoutRequiresChallenge: Bool

    public init(
        sensorId: Int32, sensorStrength: Int32, maxEnrollmentsPerUser: Int32,
        componentInfo: [ComponentInfoInternal] = [],
        resetLockoutRequiresHardwareAuthToken: Bool = false, resetLockoutRequiresChallenge: Bool = false
    ) {
        self.sensorId = sensorId
        self.sensorStrength = sensorStrength
        self.maxEnrollmentsPerUser = maxEnrollmentsPerUser
        self.componentInfo = componentInfo
        self.resetLockoutRequiresHardwareAuthToken = resetLockoutRequiresHardwareAuthToken
        self.resetLockoutRequiresChallenge = resetLockoutRequiresChallenge
    }

    /// A null component list, which Java never writes, reads as empty.
    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            sensorId: try reader.readInt32(), sensorStrength: try reader.readInt32(),
            maxEnrollmentsPerUser: try reader.readInt32(),
            componentInfo: try reader.readParcelableList(ComponentInfoInternal.self) ?? [],
            resetLockoutRequiresHardwareAuthToken: try reader.readBool(),
            resetLockoutRequiresChallenge: try reader.readBool()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(sensorId)
        parcel.append(sensorStrength)
        parcel.append(maxEnrollmentsPerUser)
        try parcel.appendParcelableList(componentInfo)
        parcel.append(resetLockoutRequiresHardwareAuthToken)
        parcel.append(resetLockoutRequiresChallenge)
    }
}

/// `android.hardware.biometrics.ComponentInfoInternal`: a part of a biometric
/// sensor, such as its matcher or firmware. Android 12 added it.
///
/// Matches `ComponentInfoInternal.writeToParcel`, unchanged from Android 12
/// through 16: five `String16`s.
public struct ComponentInfoInternal: BinderParcelable, Hashable, Sendable {

    public var componentId: String?
    public var hardwareVersion: String?
    public var firmwareVersion: String?
    public var serialNumber: String?
    public var softwareVersion: String?

    public init(
        componentId: String?, hardwareVersion: String? = nil, firmwareVersion: String? = nil,
        serialNumber: String? = nil, softwareVersion: String? = nil
    ) {
        self.componentId = componentId
        self.hardwareVersion = hardwareVersion
        self.firmwareVersion = firmwareVersion
        self.serialNumber = serialNumber
        self.softwareVersion = softwareVersion
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            componentId: try reader.readString(), hardwareVersion: try reader.readString(),
            firmwareVersion: try reader.readString(), serialNumber: try reader.readString(),
            softwareVersion: try reader.readString()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(componentId)
        parcel.appendOptionalString(hardwareVersion)
        parcel.appendOptionalString(firmwareVersion)
        parcel.appendOptionalString(serialNumber)
        parcel.appendOptionalString(softwareVersion)
    }
}
