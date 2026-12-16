import Binder

/// `android.app.time.TimeCapabilities`: what a user may do with the time
/// settings.
///
/// Matches `TimeCapabilities.writeToParcel`, unchanged from Android 12, which
/// added it, through 16.
public struct TimeCapabilities: BinderParcelable, Hashable, Sendable {

    public var user: UserHandle

    /// `Capabilities.CAPABILITY_*`: not supported (`10`), not allowed (`20`),
    /// not applicable (`30`) or possessed (`40`).
    public var configureAutoDetectionEnabledCapability: Int32

    /// The same, for setting the time by hand.
    public var setManualTimeCapability: Int32

    public init(user: UserHandle, configureAutoDetectionEnabledCapability: Int32, setManualTimeCapability: Int32) {
        self.user = user
        self.configureAutoDetectionEnabledCapability = configureAutoDetectionEnabledCapability
        self.setManualTimeCapability = setManualTimeCapability
    }

    public init(from reader: inout Parcel.Reader) throws {
        user = try UserHandle(from: &reader)
        configureAutoDetectionEnabledCapability = try reader.readInt32()
        setManualTimeCapability = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try user.write(to: &parcel)
        parcel.append(configureAutoDetectionEnabledCapability)
        parcel.append(setManualTimeCapability)
    }
}
