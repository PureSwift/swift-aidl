import Binder

/// `android.net.NetworkTemplate`: what networks to match when counting data
/// usage.
///
/// Matches `NetworkTemplate.writeToParcel` for ``AndroidRelease/current``: the
/// rule as an `int32`, the subscriber ids and Wi-Fi network keys with
/// `writeStringArray`, then what else to match as `int32`s. Before Android 14
/// the subscriber id the template was made for comes before the others.
/// Android 11 and 12 write a single Wi-Fi network as a string. Android 12 adds
/// the OEM networks, and 12 and 13 end with the subscriber id rule.
public struct NetworkTemplate: BinderParcelable, Hashable, Sendable {

    /// `NetworkTemplate.MATCH_*`, such as `MATCH_MOBILE` (`1`) or `MATCH_WIFI`
    /// (`4`).
    public var matchRule: Int32

    /// The subscriber id the template was made for. Not written from Android
    /// 14.
    public var subscriberId: String?

    /// The subscriber ids, such as IMSIs, to match.
    public var matchSubscriberIds: [String?]?

    /// The Wi-Fi networks to match: SSIDs on Android 11 and 12, which hold at
    /// most one, then `WifiInfo.getNetworkKey` values. Empty for any.
    public var matchWifiNetworkKeys: [String?]

    /// `NetworkStats.METERED_*`; `-1` matches all, as for the next four.
    public var metered: Int32

    /// `NetworkStats.ROAMING_*`.
    public var roaming: Int32

    /// `NetworkStats.DEFAULT_NETWORK_*`.
    public var defaultNetwork: Int32

    /// `TelephonyManager.NETWORK_TYPE_*`.
    public var ratType: Int32

    /// `OEM_MANAGED_*`. Not written before Android 12.
    public var oemManaged: Int32

    /// `SUBSCRIBER_ID_MATCH_RULE_EXACT` (`0`) or `SUBSCRIBER_ID_MATCH_RULE_ALL`
    /// (`1`). Written only by Android 12 and 13.
    public var subscriberIdMatchRule: Int32

    public init(
        matchRule: Int32, subscriberId: String? = nil, matchSubscriberIds: [String?]? = [],
        matchWifiNetworkKeys: [String?] = [], metered: Int32 = -1, roaming: Int32 = -1, defaultNetwork: Int32 = -1,
        ratType: Int32 = -1, oemManaged: Int32 = -1, subscriberIdMatchRule: Int32 = 0
    ) {
        self.matchRule = matchRule
        self.subscriberId = subscriberId
        self.matchSubscriberIds = matchSubscriberIds
        self.matchWifiNetworkKeys = matchWifiNetworkKeys
        self.metered = metered
        self.roaming = roaming
        self.defaultNetwork = defaultNetwork
        self.ratType = ratType
        self.oemManaged = oemManaged
        self.subscriberIdMatchRule = subscriberIdMatchRule
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        matchRule = try reader.readInt32()
        subscriberId = release < .android14 ? try reader.readString() : nil
        matchSubscriberIds = try reader.readStringArray()
        if release >= .android13 {
            matchWifiNetworkKeys = try reader.readStringArray() ?? []
        } else {
            matchWifiNetworkKeys = try reader.readString().map { [$0] } ?? []
        }
        metered = try reader.readInt32()
        roaming = try reader.readInt32()
        defaultNetwork = try reader.readInt32()
        ratType = try reader.readInt32()
        oemManaged = release >= .android12 ? try reader.readInt32() : -1
        subscriberIdMatchRule = release >= .android12 && release < .android14 ? try reader.readInt32() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(matchRule)
        if release < .android14 { parcel.appendOptionalString(subscriberId) }
        parcel.appendStringArray(matchSubscriberIds)
        if release >= .android13 {
            parcel.appendStringArray(matchWifiNetworkKeys)
        } else {
            guard matchWifiNetworkKeys.count <= 1 else {
                throw NetworkTemplateError.tooManyWifiNetworks(matchWifiNetworkKeys.count)
            }
            parcel.appendOptionalString(matchWifiNetworkKeys.first ?? nil)
        }
        parcel.append(metered)
        parcel.append(roaming)
        parcel.append(defaultNetwork)
        parcel.append(ratType)
        if release >= .android12 { parcel.append(oemManaged) }
        if release >= .android12, release < .android14 { parcel.append(subscriberIdMatchRule) }
    }
}

/// A ``NetworkTemplate`` that cannot be written.
public enum NetworkTemplateError: Error, Equatable, Sendable {

    /// Android 11 and 12 match at most one Wi-Fi network.
    case tooManyWifiNetworks(Int)
}
