import Binder

/// `android.app.time.TimeZoneCapabilities`: what a user may do with the time
/// zone settings.
///
/// Matches `TimeZoneCapabilities.writeToParcel` for
/// ``AndroidRelease/current``. Added in Android 12.
public struct TimeZoneCapabilities: BinderParcelable, Hashable, Sendable {

    public var user: UserHandle

    /// `Capabilities.CAPABILITY_*`: not supported (`10`), not allowed (`20`),
    /// not applicable (`30`) or possessed (`40`).
    public var configureAutoDetectionEnabledCapability: Int32

    /// Whether the user lets the device use its location. Android 14 and
    /// later.
    public var useLocationEnabled = false

    /// The same as ``configureAutoDetectionEnabledCapability``, for detecting
    /// it from the location.
    public var configureGeoDetectionEnabledCapability: Int32

    /// The same, for setting it by hand.
    public var setManualTimeZoneCapability: Int32

    /// The same, for notifications when it changes. Android 16 and later.
    public var configureNotificationsEnabledCapability: Int32 = 20

    public init(
        user: UserHandle, configureAutoDetectionEnabledCapability: Int32,
        configureGeoDetectionEnabledCapability: Int32, setManualTimeZoneCapability: Int32
    ) {
        self.user = user
        self.configureAutoDetectionEnabledCapability = configureAutoDetectionEnabledCapability
        self.configureGeoDetectionEnabledCapability = configureGeoDetectionEnabledCapability
        self.setManualTimeZoneCapability = setManualTimeZoneCapability
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        user = try UserHandle(from: &reader)
        configureAutoDetectionEnabledCapability = try reader.readInt32()
        if release >= .android14 { useLocationEnabled = try reader.readBool() }
        configureGeoDetectionEnabledCapability = try reader.readInt32()
        setManualTimeZoneCapability = try reader.readInt32()
        if release >= .android16 { configureNotificationsEnabledCapability = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try user.write(to: &parcel)
        parcel.append(configureAutoDetectionEnabledCapability)
        if release >= .android14 { parcel.append(useLocationEnabled) }
        parcel.append(configureGeoDetectionEnabledCapability)
        parcel.append(setManualTimeZoneCapability)
        if release >= .android16 { parcel.append(configureNotificationsEnabledCapability) }
    }
}
