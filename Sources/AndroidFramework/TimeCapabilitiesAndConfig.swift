import Binder

/// `android.app.time.TimeCapabilitiesAndConfig`: a user's time settings, and
/// which of them they may change.
///
/// Matches `TimeCapabilitiesAndConfig.writeToParcel`, unchanged from Android
/// 12, which added it, through 16.
public struct TimeCapabilitiesAndConfig: BinderParcelable, Equatable, Sendable {

    /// Java does not allow nil.
    public var capabilities: TimeCapabilities?

    /// Java does not allow nil.
    public var configuration: TimeConfiguration?

    public init(capabilities: TimeCapabilities?, configuration: TimeConfiguration?) {
        self.capabilities = capabilities
        self.configuration = configuration
    }

    public init(from reader: inout Parcel.Reader) throws {
        capabilities = try reader.readParcelable(TimeCapabilities.self)
        configuration = try reader.readParcelable(TimeConfiguration.self)
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(capabilities)
        try parcel.appendParcelable(configuration)
    }
}
