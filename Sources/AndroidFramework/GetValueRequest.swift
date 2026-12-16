import Binder

/// `android.service.settings.preferences.GetValueRequest`: asks for a
/// setting's value.
///
/// Matches `GetValueRequest.writeToParcel` on Android 16, which added it.
public struct GetValueRequest: BinderParcelable, Hashable, Sendable {

    /// The settings screen. Java does not allow nil.
    public var screenKey: String?

    /// The setting in it. Java does not allow nil.
    public var preferenceKey: String?

    public init(screenKey: String?, preferenceKey: String?) {
        self.screenKey = screenKey
        self.preferenceKey = preferenceKey
    }

    public init(from reader: inout Parcel.Reader) throws {
        screenKey = try reader.readString8()
        preferenceKey = try reader.readString8()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(screenKey)
        parcel.appendString8(preferenceKey)
    }
}
