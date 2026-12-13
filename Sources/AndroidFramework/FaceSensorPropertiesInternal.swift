import Binder

/// `android.hardware.face.FaceSensorPropertiesInternal`: what a face
/// sensor can do. Added in Android 12.
///
/// Matches `FaceSensorPropertiesInternal.writeToParcel`, unchanged from
/// Android 12 through 16: the ``SensorPropertiesInternal`` fields, the
/// sensor type as an `int32`, then whether it supports face detection and
/// self illumination, each a boolean `int32`.
public struct FaceSensorPropertiesInternal: BinderParcelable, Hashable, Sendable {

    /// The properties every biometric sensor has.
    public var properties: SensorPropertiesInternal

    /// `FaceSensorProperties.TYPE_*`: `TYPE_UNKNOWN` (`0`), `TYPE_RGB` (`1`)
    /// or `TYPE_IR` (`2`).
    public var sensorType: Int32

    public var supportsFaceDetection: Bool
    public var supportsSelfIllumination: Bool

    public init(
        properties: SensorPropertiesInternal, sensorType: Int32, supportsFaceDetection: Bool,
        supportsSelfIllumination: Bool
    ) {
        self.properties = properties
        self.sensorType = sensorType
        self.supportsFaceDetection = supportsFaceDetection
        self.supportsSelfIllumination = supportsSelfIllumination
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            properties: try SensorPropertiesInternal(from: &reader), sensorType: try reader.readInt32(),
            supportsFaceDetection: try reader.readBool(), supportsSelfIllumination: try reader.readBool()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        try properties.write(to: &parcel)
        parcel.append(sensorType)
        parcel.append(supportsFaceDetection)
        parcel.append(supportsSelfIllumination)
    }
}
