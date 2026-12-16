import Binder

/// `android.bluetooth.le.DistanceMeasurementMethod`: a way to measure the
/// distance to a Bluetooth device.
///
/// Matches `DistanceMeasurementMethod.writeToParcel`, unchanged from Android
/// 14, which added it, through 16.
public struct DistanceMeasurementMethod: BinderParcelable, Hashable, Sendable {

    /// `DISTANCE_MEASUREMENT_METHOD_*`: `0` automatic, `1` RSSI, `2` channel
    /// sounding.
    public var id: Int32

    public var isAzimuthAngleSupported = false
    public var isAltitudeAngleSupported = false

    public init(id: Int32, isAzimuthAngleSupported: Bool = false, isAltitudeAngleSupported: Bool = false) {
        self.id = id
        self.isAzimuthAngleSupported = isAzimuthAngleSupported
        self.isAltitudeAngleSupported = isAltitudeAngleSupported
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readInt32()
        isAzimuthAngleSupported = try reader.readBool()
        isAltitudeAngleSupported = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        parcel.append(isAzimuthAngleSupported)
        parcel.append(isAltitudeAngleSupported)
    }
}
