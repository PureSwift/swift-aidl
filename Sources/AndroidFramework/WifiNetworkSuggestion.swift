import Binder

/// `android.net.wifi.WifiNetworkSuggestion`: a Wi-Fi network that an app
/// suggests to connect to.
///
/// Matches `WifiNetworkSuggestion.writeToParcel` for
/// ``AndroidRelease/current``.
public struct WifiNetworkSuggestion: BinderParcelable, Equatable, Sendable {

    public var wifiConfiguration: WifiConfiguration?

    /// Set when the network is a Passpoint one.
    public var passpointConfiguration: PasspointConfiguration?

    /// Tell the app after connecting.
    public var isAppInteractionRequired = false

    /// Needs the user, such as at a captive portal.
    public var isUserInteractionRequired = false

    public var isUserAllowedToManuallyConnect = true
    public var isInitialAutoJoinEnabled = true

    /// Higher ones are used first. Android 12 and later.
    public var priorityGroup: Int32 = 0

    public init(wifiConfiguration: WifiConfiguration?, passpointConfiguration: PasspointConfiguration?) {
        self.wifiConfiguration = wifiConfiguration
        self.passpointConfiguration = passpointConfiguration
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        wifiConfiguration = try reader.readParcelable(WifiConfiguration.self)
        passpointConfiguration = try reader.readParcelable(PasspointConfiguration.self)
        isAppInteractionRequired = try reader.readBool()
        isUserInteractionRequired = try reader.readBool()
        isUserAllowedToManuallyConnect = try reader.readBool()
        isInitialAutoJoinEnabled = try reader.readBool()
        if release >= .android12 { priorityGroup = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try parcel.appendParcelable(wifiConfiguration)
        try parcel.appendParcelable(passpointConfiguration)
        parcel.append(isAppInteractionRequired)
        parcel.append(isUserInteractionRequired)
        parcel.append(isUserAllowedToManuallyConnect)
        parcel.append(isInitialAutoJoinEnabled)
        if release >= .android12 { parcel.append(priorityGroup) }
    }
}
