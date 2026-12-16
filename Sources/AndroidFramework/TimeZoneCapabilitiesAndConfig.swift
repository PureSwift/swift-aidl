import Binder

/// `android.app.time.TimeZoneCapabilitiesAndConfig`: a user's time zone
/// settings, and which of them they may change.
///
/// Matches `TimeZoneCapabilitiesAndConfig.writeToParcel` for
/// ``AndroidRelease/current``. Added in Android 12.
public struct TimeZoneCapabilitiesAndConfig: BinderParcelable, Equatable, Sendable {

    /// Java does not allow nil. Android 14 and later.
    public var detectorStatus: TimeZoneDetectorStatus?

    /// Java does not allow nil.
    public var capabilities: TimeZoneCapabilities?

    /// Java does not allow nil.
    public var configuration: TimeZoneConfiguration?

    public init(
        detectorStatus: TimeZoneDetectorStatus?, capabilities: TimeZoneCapabilities?,
        configuration: TimeZoneConfiguration?
    ) {
        self.detectorStatus = detectorStatus
        self.capabilities = capabilities
        self.configuration = configuration
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        if release >= .android14 { detectorStatus = try reader.readParcelable(TimeZoneDetectorStatus.self) }
        capabilities = try reader.readParcelable(TimeZoneCapabilities.self)
        configuration = try reader.readParcelable(TimeZoneConfiguration.self)
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        if release >= .android14 { try parcel.appendParcelable(detectorStatus) }
        try parcel.appendParcelable(capabilities)
        try parcel.appendParcelable(configuration)
    }
}
