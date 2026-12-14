import Binder

/// `android.net.NetworkScorerAppData`: an app that can score networks.
///
/// Matches `NetworkScorerAppData.writeToParcel`, unchanged from Android 11
/// through 16: the uid as an `int32`, the recommendation service, its label
/// as a string, the activity, then the notification channel as a string.
/// `ComponentName.writeToParcel` writes the service and the activity: in
/// place, or a null string for null.
public struct NetworkScorerAppData: BinderParcelable, Hashable, Sendable {

    public var packageUid: Int32
    public var recommendationService: ComponentName?
    public var recommendationServiceLabel: String?

    /// Asks the user whether to turn on connecting to open Wi-Fi.
    public var enableUseOpenWifiActivity: ComponentName?
    public var networkAvailableNotificationChannelId: String?

    public init(
        packageUid: Int32, recommendationService: ComponentName?, recommendationServiceLabel: String? = nil,
        enableUseOpenWifiActivity: ComponentName? = nil, networkAvailableNotificationChannelId: String? = nil
    ) {
        self.packageUid = packageUid
        self.recommendationService = recommendationService
        self.recommendationServiceLabel = recommendationServiceLabel
        self.enableUseOpenWifiActivity = enableUseOpenWifiActivity
        self.networkAvailableNotificationChannelId = networkAvailableNotificationChannelId
    }

    public init(from reader: inout Parcel.Reader) throws {
        packageUid = try reader.readInt32()
        recommendationService = try reader.readComponentName()
        recommendationServiceLabel = try reader.readString()
        enableUseOpenWifiActivity = try reader.readComponentName()
        networkAvailableNotificationChannelId = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(packageUid)
        try parcel.appendComponentName(recommendationService)
        parcel.appendOptionalString(recommendationServiceLabel)
        try parcel.appendComponentName(enableUseOpenWifiActivity)
        parcel.appendOptionalString(networkAvailableNotificationChannelId)
    }
}
