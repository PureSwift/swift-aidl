import Binder

/// `android.app.time.TimeZoneConfiguration`: the time zone settings of a
/// user, or changes to them.
///
/// Matches `TimeZoneConfiguration.writeToParcel`, unchanged from Android 12,
/// which added it, through 16.
public struct TimeZoneConfiguration: BinderParcelable, Equatable, Sendable {

    /// What is set, by name.
    public var properties = Bundle()

    public init(properties: Bundle = Bundle()) {
        self.properties = properties
    }

    /// Set the time zone automatically. Nil if not set.
    public var autoDetectionEnabled: Bool? {
        get { flag("autoDetectionEnabled") }
        set { properties["autoDetectionEnabled"] = newValue.map { .bool($0) } }
    }

    /// Use the location to detect the time zone. Nil if not set.
    public var geoDetectionEnabled: Bool? {
        get { flag("geoDetectionEnabled") }
        set { properties["geoDetectionEnabled"] = newValue.map { .bool($0) } }
    }

    /// Tell the user when the time zone changes. Android 16 and
    /// later. Nil if not set.
    public var notificationsEnabled: Bool? {
        get { flag("notificationsEnabled") }
        set { properties["notificationsEnabled"] = newValue.map { .bool($0) } }
    }

    private func flag(_ key: String) -> Bool? {
        guard case let .bool(value) = properties[key] else { return nil }
        return value
    }

    public init(from reader: inout Parcel.Reader) throws {
        properties = try reader.readRequiredBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendBundle(properties)
    }
}
