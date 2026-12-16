import Binder

/// `android.location.Location`: where the device was at some time.
///
/// Matches `Location.writeToParcel` for ``AndroidRelease/current``. Android
/// 11 writes every field, with `0` for those that are not known. Later
/// releases write which are known before the rest, and leave out the others.
public struct Location: BinderParcelable, Equatable, Sendable {

    /// What found the location, such as `"gps"`.
    public var provider: String?

    /// In milliseconds since 1970.
    public var timeMillis: Int64 = 0

    /// Since the device started.
    public var elapsedRealtimeNanos: Int64 = 0

    public var elapsedRealtimeUncertaintyNanos: Double?

    /// In degrees.
    public var latitude: Double

    /// In degrees.
    public var longitude: Double

    /// In meters above the WGS84 ellipsoid.
    public var altitude: Double?

    /// In meters per second.
    public var speed: Float?

    /// In degrees clockwise from north.
    public var bearing: Float?

    /// The radius in meters that the location is within, 68 times in 100.
    public var horizontalAccuracyMeters: Float?

    public var verticalAccuracyMeters: Float?
    public var speedAccuracyMetersPerSecond: Float?
    public var bearingAccuracyDegrees: Float?

    /// Above mean sea level. Android 14 and later.
    public var mslAltitudeMeters: Double?

    /// Android 14 and later.
    public var mslAltitudeAccuracyMeters: Float?

    /// An app made the location up, to test with.
    public var isMock = false

    public var extras: Bundle?

    public init(provider: String?, latitude: Double, longitude: Double) {
        self.provider = provider
        self.latitude = latitude
        self.longitude = longitude
    }

    /// Bits of `mFieldsMask`.
    private enum Field {
        static let altitude: Int32 = 1 << 0
        static let speed: Int32 = 1 << 1
        static let bearing: Int32 = 1 << 2
        static let horizontalAccuracy: Int32 = 1 << 3
        static let mock: Int32 = 1 << 4
        static let verticalAccuracy: Int32 = 1 << 5
        static let speedAccuracy: Int32 = 1 << 6
        static let bearingAccuracy: Int32 = 1 << 7
        static let elapsedRealtimeUncertainty: Int32 = 1 << 8
        static let mslAltitude: Int32 = 1 << 9
        static let mslAltitudeAccuracy: Int32 = 1 << 10
    }

    private func fields(for release: AndroidRelease) -> Int32 {
        var fields: Int32 = 0
        if altitude != nil { fields |= Field.altitude }
        if speed != nil { fields |= Field.speed }
        if bearing != nil { fields |= Field.bearing }
        if horizontalAccuracyMeters != nil { fields |= Field.horizontalAccuracy }
        if isMock { fields |= Field.mock }
        if verticalAccuracyMeters != nil { fields |= Field.verticalAccuracy }
        if speedAccuracyMetersPerSecond != nil { fields |= Field.speedAccuracy }
        if bearingAccuracyDegrees != nil { fields |= Field.bearingAccuracy }
        if elapsedRealtimeUncertaintyNanos != nil { fields |= Field.elapsedRealtimeUncertainty }
        if release >= .android14 {
            if mslAltitudeMeters != nil { fields |= Field.mslAltitude }
            if mslAltitudeAccuracyMeters != nil { fields |= Field.mslAltitudeAccuracy }
        }
        return fields
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        guard release >= .android12 else {
            self = try Self.readAndroid11(from: &reader)
            return
        }
        provider = release >= .android13 ? try reader.readString8() : try reader.readString()
        let fields = try reader.readInt32()
        func double(_ field: Int32, _ reader: inout Parcel.Reader) throws -> Double? {
            fields & field != 0 ? try reader.readDouble() : nil
        }
        func float(_ field: Int32, _ reader: inout Parcel.Reader) throws -> Float? {
            fields & field != 0 ? try reader.readFloat() : nil
        }
        timeMillis = try reader.readInt64()
        elapsedRealtimeNanos = try reader.readInt64()
        elapsedRealtimeUncertaintyNanos = try double(Field.elapsedRealtimeUncertainty, &reader)
        latitude = try reader.readDouble()
        longitude = try reader.readDouble()
        altitude = try double(Field.altitude, &reader)
        speed = try float(Field.speed, &reader)
        bearing = try float(Field.bearing, &reader)
        horizontalAccuracyMeters = try float(Field.horizontalAccuracy, &reader)
        verticalAccuracyMeters = try float(Field.verticalAccuracy, &reader)
        speedAccuracyMetersPerSecond = try float(Field.speedAccuracy, &reader)
        bearingAccuracyDegrees = try float(Field.bearingAccuracy, &reader)
        if release >= .android14 {
            mslAltitudeMeters = try double(Field.mslAltitude, &reader)
            mslAltitudeAccuracyMeters = try float(Field.mslAltitudeAccuracy, &reader)
        }
        isMock = fields & Field.mock != 0
        extras = try reader.readBundle()
    }

    private static func readAndroid11(from reader: inout Parcel.Reader) throws -> Location {
        var location = Location(provider: try reader.readString(), latitude: 0, longitude: 0)
        location.timeMillis = try reader.readInt64()
        location.elapsedRealtimeNanos = try reader.readInt64()
        let uncertainty = try reader.readDouble()
        let fields = try reader.readInt32()
        location.latitude = try reader.readDouble()
        location.longitude = try reader.readDouble()
        let height = try reader.readDouble()
        let floats = try (0 ..< 6).map { _ in try reader.readFloat() }
        func known<Value>(_ field: Int32, _ value: Value) -> Value? { fields & field != 0 ? value : nil }
        location.elapsedRealtimeUncertaintyNanos = known(Field.elapsedRealtimeUncertainty, uncertainty)
        location.altitude = known(Field.altitude, height)
        location.speed = known(Field.speed, floats[0])
        location.bearing = known(Field.bearing, floats[1])
        location.horizontalAccuracyMeters = known(Field.horizontalAccuracy, floats[2])
        location.verticalAccuracyMeters = known(Field.verticalAccuracy, floats[3])
        location.speedAccuracyMetersPerSecond = known(Field.speedAccuracy, floats[4])
        location.bearingAccuracyDegrees = known(Field.bearingAccuracy, floats[5])
        location.isMock = fields & Field.mock != 0
        location.extras = try reader.readBundle()
        return location
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        let floats = [
            speed, bearing, horizontalAccuracyMeters, verticalAccuracyMeters, speedAccuracyMetersPerSecond,
            bearingAccuracyDegrees,
        ]
        guard release >= .android12 else {
            parcel.appendOptionalString(provider)
            parcel.append(timeMillis)
            parcel.append(elapsedRealtimeNanos)
            parcel.appendDouble(elapsedRealtimeUncertaintyNanos ?? 0)
            parcel.append(fields(for: release))
            for value in [latitude, longitude, altitude ?? 0] { parcel.appendDouble(value) }
            for value in floats { parcel.appendFloat(value ?? 0) }
            try parcel.appendBundle(extras)
            return
        }
        if release >= .android13 { parcel.appendString8(provider) } else { parcel.appendOptionalString(provider) }
        parcel.append(fields(for: release))
        parcel.append(timeMillis)
        parcel.append(elapsedRealtimeNanos)
        for value in [elapsedRealtimeUncertaintyNanos, latitude, longitude, altitude] {
            if let value { parcel.appendDouble(value) }
        }
        for value in floats { if let value { parcel.appendFloat(value) } }
        if release >= .android14 {
            if let mslAltitudeMeters { parcel.appendDouble(mslAltitudeMeters) }
            if let mslAltitudeAccuracyMeters { parcel.appendFloat(mslAltitudeAccuracyMeters) }
        }
        try parcel.appendBundle(extras)
    }
}
