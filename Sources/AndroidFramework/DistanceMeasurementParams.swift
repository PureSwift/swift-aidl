import Binder

/// `android.bluetooth.le.DistanceMeasurementParams`: how to measure the
/// distance to a Bluetooth device.
///
/// Matches `DistanceMeasurementParams.writeToParcel` for
/// ``AndroidRelease/current``, from Android 14, which added it. Before
/// Android 16 the parcelables in it are written with their class names.
public struct DistanceMeasurementParams: BinderParcelable, Hashable, Sendable {

    public var device: BluetoothDevice
    public var durationSeconds: Int32 = .max

    /// `REPORT_FREQUENCY_*`: `0` low, `1` medium, `2` high.
    public var frequency: Int32 = 0

    /// `DistanceMeasurementMethod.DISTANCE_MEASUREMENT_METHOD_*`.
    public var methodId: Int32 = 1

    /// Android 15 and later.
    public var channelSoundingParams: ChannelSoundingParams?

    public init(device: BluetoothDevice, durationSeconds: Int32 = .max, frequency: Int32 = 0, methodId: Int32 = 1) {
        self.device = device
        self.durationSeconds = durationSeconds
        self.frequency = frequency
        self.methodId = methodId
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        if release >= .android16 {
            device = try BluetoothDevice(from: &reader)
        } else {
            guard let device = try reader.readParcelable(BluetoothDevice.self) else {
                throw ParcelError.invalidLength(-1)
            }
            self.device = device
        }
        durationSeconds = try reader.readInt32()
        frequency = try reader.readInt32()
        methodId = try reader.readInt32()
        if release >= .android16 {
            channelSoundingParams = try reader.readPresent(ChannelSoundingParams.self)
        } else if release >= .android15 {
            channelSoundingParams = try reader.readParcelable(ChannelSoundingParams.self)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        if release >= .android16 {
            try device.write(to: &parcel)
        } else {
            try parcel.appendParcelable(device)
        }
        parcel.append(durationSeconds)
        parcel.append(frequency)
        parcel.append(methodId)
        if release >= .android16 {
            try parcel.appendPresent(channelSoundingParams)
        } else if release >= .android15 {
            try parcel.appendParcelable(channelSoundingParams)
        }
    }
}

/// `android.bluetooth.le.ChannelSoundingParams`: where the devices are, for
/// Bluetooth channel sounding.
///
/// Matches `ChannelSoundingParams.writeToParcel`, unchanged from Android 15,
/// which added it, through 16.
public struct ChannelSoundingParams: BinderParcelable, Hashable, Sendable {

    /// `SIGHT_TYPE_*`: `0` unknown, `1` in line of sight, `2` not.
    public var sightType: Int32 = 0

    /// `LOCATION_TYPE_*`: `0` unknown, `1` indoors, `2` outdoors.
    public var locationType: Int32 = 0

    /// `CS_SECURITY_LEVEL_*`, from `1` to `4`, or `0` for unknown.
    public var csSecurityLevel: Int32 = 1

    public init(sightType: Int32 = 0, locationType: Int32 = 0, csSecurityLevel: Int32 = 1) {
        self.sightType = sightType
        self.locationType = locationType
        self.csSecurityLevel = csSecurityLevel
    }

    public init(from reader: inout Parcel.Reader) throws {
        sightType = try reader.readInt32()
        locationType = try reader.readInt32()
        csSecurityLevel = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(sightType)
        parcel.append(locationType)
        parcel.append(csSecurityLevel)
    }
}
