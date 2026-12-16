import Binder

/// `android.service.settings.preferences.SetValueRequest`: asks to change a
/// setting.
///
/// Matches `SetValueRequest.writeToParcel` on Android 16, which added it.
public struct SetValueRequest: BinderParcelable, Hashable, Sendable {

    /// The settings screen. Java does not allow nil.
    public var screenKey: String?

    /// The setting in it. Java does not allow nil.
    public var preferenceKey: String?

    /// What to change it to. Java does not allow nil.
    public var preferenceValue: SettingsPreferenceValue?

    public init(screenKey: String?, preferenceKey: String?, preferenceValue: SettingsPreferenceValue?) {
        self.screenKey = screenKey
        self.preferenceKey = preferenceKey
        self.preferenceValue = preferenceValue
    }

    public init(from reader: inout Parcel.Reader) throws {
        screenKey = try reader.readString8()
        preferenceKey = try reader.readString8()
        preferenceValue = try reader.readParcelable(SettingsPreferenceValue.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(screenKey)
        parcel.appendString8(preferenceKey)
        try parcel.appendParcelable(preferenceValue)
    }
}
