import Binder

/// `android.bluetooth.le.DistanceMeasurementResult`: how far away a Bluetooth
/// device is. A value that was not measured is not a number, and so is not
/// equal to itself.
///
/// Matches `DistanceMeasurementResult.writeToParcel` for
/// ``AndroidRelease/current``, from Android 14, which added it.
public struct DistanceMeasurementResult: BinderParcelable, Hashable, Sendable {

    public var meters: Double
    public var errorMeters: Double

    /// In degrees, as are the other angles.
    public var azimuthAngle: Double = .nan

    public var errorAzimuthAngle: Double = .nan
    public var altitudeAngle: Double = .nan
    public var errorAltitudeAngle: Double = .nan

    /// Android 15 and later.
    public var delaySpreadMeters: Double = .nan

    /// From `0` to `1`. Android 15 and later.
    public var confidenceLevel: Double = .nan

    /// `NADM_*`: how likely it is that the signal was tampered with. Android
    /// 15 and later.
    public var detectedAttackLevel: Int32 = 0xFF

    /// Android 15 and later.
    public var velocityMetersPerSecond: Double = .nan

    /// Since boot. Android 16 and later.
    public var measurementTimestampNanos: Int64 = -1

    public init(meters: Double, errorMeters: Double) {
        self.meters = meters
        self.errorMeters = errorMeters
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        meters = try reader.readDouble()
        errorMeters = try reader.readDouble()
        azimuthAngle = try reader.readDouble()
        errorAzimuthAngle = try reader.readDouble()
        altitudeAngle = try reader.readDouble()
        errorAltitudeAngle = try reader.readDouble()
        if release >= .android15 {
            delaySpreadMeters = try reader.readDouble()
            confidenceLevel = try reader.readDouble()
            detectedAttackLevel = try reader.readInt32()
            velocityMetersPerSecond = try reader.readDouble()
        }
        if release >= .android16 { measurementTimestampNanos = try reader.readInt64() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendDouble(meters)
        parcel.appendDouble(errorMeters)
        parcel.appendDouble(azimuthAngle)
        parcel.appendDouble(errorAzimuthAngle)
        parcel.appendDouble(altitudeAngle)
        parcel.appendDouble(errorAltitudeAngle)
        if release >= .android15 {
            parcel.appendDouble(delaySpreadMeters)
            parcel.appendDouble(confidenceLevel)
            parcel.append(detectedAttackLevel)
            parcel.appendDouble(velocityMetersPerSecond)
        }
        if release >= .android16 { parcel.append(measurementTimestampNanos) }
    }
}
