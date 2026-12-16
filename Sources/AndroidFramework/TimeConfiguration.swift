import Binder

/// `android.app.time.TimeConfiguration`: the time settings of a user, or
/// changes to them.
///
/// Matches `TimeConfiguration.writeToParcel`, unchanged from Android 12,
/// which added it, through 16.
public struct TimeConfiguration: BinderParcelable, Equatable, Sendable {

    /// What is set, by name.
    public var properties = Bundle()

    public init(properties: Bundle = Bundle()) {
        self.properties = properties
    }

    /// Set the time automatically. Nil if not set.
    public var autoDetectionEnabled: Bool? {
        get { flag("autoDetectionEnabled") }
        set { properties["autoDetectionEnabled"] = newValue.map { .bool($0) } }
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
