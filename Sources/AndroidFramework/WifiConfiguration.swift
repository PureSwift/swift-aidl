import Binder

/// `android.net.wifi.WifiConfiguration`: a saved or suggested Wi-Fi network.
///
/// Matches `WifiConfiguration.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Changes |
/// |---|---|
/// | 11 | the base layout |
/// | 12 | adds the deletion priority, security parameters (written in place), OEM paid and private, carrier merged, when the recent failure was recorded, when the randomized MAC changed, and the subscription ID |
/// | 13 | security parameters become parcelables; adds DBS secondary internet (13 only), repeater, restricted, the subscription group, the BSSID allowlist, and the DPP fields |
/// | 14 | adds whether it is connected, user selected, whether the key changed, and the encrypted key and IV |
/// | 15 | adds sending the DHCP hostname, IP provisioning timeout, vendor data, and Wi-Fi 7 |
/// | 16 | unchanged |
///
/// See ``NetworkSelectionStatus`` for its own changes. Bit sets are written as
/// the set bits' indices, ascending.
public struct WifiConfiguration: BinderParcelable, Equatable, Sendable {

    /// `WifiConfiguration.NetworkSelectionStatus`, written in place:
    ///
    /// | Android | Changes |
    /// |---|---|
    /// | 11 | status, disable reason, a counter per disable reason, disable time, BSSID, connect choice, ever connected |
    /// | 12 | three more disable reasons; adds the connect choice RSSI and never detecting a captive portal |
    /// | 13 | adds the candidate and last used security parameters |
    /// | 14 | two more disable reasons; adds the disable end time |
    /// | 15 | one more disable reason; adds ever validating internet access |
    public struct NetworkSelectionStatus: Equatable, Sendable {

        /// `NETWORK_SELECTION_ENABLED`, `_TEMPORARY_DISABLED` or
        /// `_PERMANENTLY_DISABLED`.
        public var status: Int32 = 0

        /// `DISABLED_*`.
        public var disableReason: Int32 = 0

        /// A counter per disable reason, `DISABLED_NONE` first. Written padded
        /// with zeros or cut to the release's number of reasons, and read
        /// without trailing zeros.
        public var disableReasonCounters: [Int32] = []

        /// Wall-clock milliseconds.
        public var disableTime: Int64 = -1

        /// Android 14 added it.
        public var disableEndTime: Int64 = -1
        public var bssid: String?
        public var connectChoice: String?

        /// Sent only with a connect choice. Android 12 added it.
        public var connectChoiceRssi: Int32 = 0
        public var hasEverConnected: Bool = false

        /// Android 12 added it.
        public var hasNeverDetectedCaptivePortal: Bool = true

        /// Android 15 added it.
        public var hasEverValidatedInternetAccess: Bool = false

        /// Android 13 added it, as it did the next.
        public var candidateSecurityParams: SecurityParams?
        public var lastUsedSecurityParams: SecurityParams?

        public init() {}

        /// `NETWORK_SELECTION_DISABLED_MAX`, the number of counters.
        static var disableReasonCount: Int {
            switch AndroidRelease.current {
            case ..<AndroidRelease.android12: 10
            case ..<AndroidRelease.android14: 13
            case ..<AndroidRelease.android15: 15
            default: 16
            }
        }

        init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            status = try reader.readInt32()
            disableReason = try reader.readInt32()
            disableReasonCounters = try (0 ..< Self.disableReasonCount).map { _ in try reader.readInt32() }
            while disableReasonCounters.last == 0 { disableReasonCounters.removeLast() }
            disableTime = try reader.readInt64()
            if release >= .android14 { disableEndTime = try reader.readInt64() }
            bssid = try reader.readString()
            if try reader.readInt32() == 1 {
                connectChoice = try reader.readString()
                if release >= .android12 { connectChoiceRssi = try reader.readInt32() }
            }
            hasEverConnected = try reader.readInt32() != 0
            if release >= .android12 { hasNeverDetectedCaptivePortal = try reader.readInt32() != 0 }
            if release >= .android15 { hasEverValidatedInternetAccess = try reader.readBool() }
            if release >= .android13 {
                candidateSecurityParams = try reader.readParcelable(SecurityParams.self)
                lastUsedSecurityParams = try reader.readParcelable(SecurityParams.self)
            }
        }

        func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(status)
            parcel.append(disableReason)
            for index in 0 ..< Self.disableReasonCount {
                parcel.append(index < disableReasonCounters.count ? disableReasonCounters[index] : 0)
            }
            parcel.append(disableTime)
            if release >= .android14 { parcel.append(disableEndTime) }
            parcel.appendOptionalString(bssid)
            if let connectChoice {
                parcel.append(Int32(1))  // CONNECT_CHOICE_EXISTS
                parcel.append(connectChoice)
                if release >= .android12 { parcel.append(connectChoiceRssi) }
            } else {
                parcel.append(Int32(-1))  // CONNECT_CHOICE_NOT_EXISTS
            }
            parcel.append(hasEverConnected)
            if release >= .android12 { parcel.append(hasNeverDetectedCaptivePortal) }
            if release >= .android15 { parcel.append(hasEverValidatedInternetAccess) }
            if release >= .android13 {
                try parcel.appendParcelable(candidateSecurityParams)
                try parcel.appendParcelable(lastUsedSecurityParams)
            }
        }
    }

    /// `INVALID_NETWORK_ID`.
    public var networkId: Int32 = -1

    /// `Status.CURRENT`, `DISABLED` or `ENABLED`.
    public var status: Int32 = 1
    public var networkSelectionStatus = NetworkSelectionStatus()

    /// Quoted for UTF-8 names, else hexadecimal.
    public var ssid: String?
    public var bssid: String?
    public var apBand: Int32 = 0
    public var apChannel: Int32 = 0
    public var fqdn: String?
    public var providerFriendlyName: String?
    public var isHomeProviderNetwork: Bool = false
    public var roamingConsortiumIds: [Int64] = []
    public var preSharedKey: String?

    /// Always four keys on the wire: written padded with `nil` or cut to four.
    public var wepKeys: [String?] = [nil, nil, nil, nil]
    public var wepTxKeyIndex: Int32 = 0
    public var priority: Int32 = 0

    /// Android 12 added it.
    public var deletionPriority: Int32 = 0
    public var isHiddenSsid: Bool = false
    public var requiresPmf: Bool = false
    public var updateIdentifier: String?
    public var allowedKeyManagement: Set<Int32> = []
    public var allowedProtocols: Set<Int32> = []
    public var allowedAuthAlgorithms: Set<Int32> = []
    public var allowedPairwiseCiphers: Set<Int32> = []
    public var allowedGroupCiphers: Set<Int32> = []
    public var allowedGroupManagementCiphers: Set<Int32> = []
    public var allowedSuiteBCiphers: Set<Int32> = []

    /// Android 12 added it. Null entries, which Java can read, are dropped.
    public var securityParams: [SecurityParams] = []
    public var enterpriseConfig: WifiEnterpriseConfig? = WifiEnterpriseConfig()
    public var ipConfiguration: IpConfiguration? = IpConfiguration()
    public var dhcpServer: String?
    public var defaultGatewayMacAddress: String?
    public var hasValidatedInternetAccess: Bool = false
    public var isLegacyPasspointConfig: Bool = false
    public var isEphemeral: Bool = false
    public var isTrusted: Bool = true

    /// Android 12 added it, as it did the next two.
    public var isOemPaid: Bool = false
    public var isOemPrivate: Bool = false
    public var isCarrierMerged: Bool = false
    public var isFromWifiNetworkSuggestion: Bool = false
    public var isFromWifiNetworkSpecifier: Bool = false

    /// Written on Android 13 only.
    public var isDbsSecondaryInternet: Bool = false
    public var meteredHint: Bool = false

    /// Android 13 added it.
    public var isRepeaterEnabled: Bool = false

    /// `METERED_OVERRIDE_*`.
    public var meteredOverride: Int32 = 0
    public var usesExternalScores: Bool = false
    public var creatorUid: Int32 = -1
    public var lastConnectUid: Int32 = 0
    public var lastUpdateUid: Int32 = -1
    public var creatorName: String?
    public var lastUpdateName: String?
    public var numScorerOverride: Int32 = 0
    public var numScorerOverrideAndSwitchedNetwork: Int32 = 0
    public var numAssociation: Int32 = 0
    public var allowsAutojoin: Bool = true
    public var numNoInternetAccessReports: Int32 = 0
    public var isNoInternetAccessExpected: Bool = false
    public var isShared: Bool = true
    public var passpointManagementObjectTree: String?

    /// `RecentFailure`'s association status.
    public var recentFailureAssociationStatus: Int32 = 0

    /// When the recent failure was recorded, in milliseconds since boot.
    /// Android 12 added it.
    public var recentFailureLastUpdateTimeSinceBootMillis: Int64 = 0
    public var randomizedMacAddress: MacAddress?

    /// `RANDOMIZATION_*`.
    public var macRandomizationSetting: Int32 = 1

    /// Android 15 added it.
    public var isSendDhcpHostnameEnabled: Bool = true
    public var isOsu: Bool = false
    public var randomizedMacExpirationTimeMs: Int64 = 0

    /// Android 12 added it.
    public var randomizedMacLastModifiedTimeMs: Int64 = 0

    /// `TelephonyManager.UNKNOWN_CARRIER_ID`.
    public var carrierId: Int32 = -1
    public var passpointUniqueId: String?

    /// `SubscriptionManager.INVALID_SUBSCRIPTION_ID`. Android 12 added it.
    public var subscriptionId: Int32 = -1

    /// Android 13 added it, as it did the fields up to ``dppNetAccessKey``.
    public var isRestricted: Bool = false
    public var subscriptionGroup: ParcelUuid?

    /// Null entries, which Java can read, are dropped.
    public var bssidAllowlist: [MacAddress]?
    public var isDppConfigurator: Bool = false
    public var dppPrivateEcKey: [UInt8] = []
    public var dppConnector: [UInt8] = []
    public var dppCSignKey: [UInt8] = []
    public var dppNetAccessKey: [UInt8] = []

    /// Android 14 added it, as it did the fields up to
    /// ``encryptedPreSharedKeyIv``.
    public var isCurrentlyConnected: Bool = false
    public var isUserSelected: Bool = false
    public var hasPreSharedKeyChanged: Bool = false
    public var encryptedPreSharedKey: [UInt8] = []
    public var encryptedPreSharedKeyIv: [UInt8] = []

    /// Android 15 added it, as it did the next two.
    public var ipProvisioningTimedOut: Bool = false
    public var vendorData: [OuiKeyedData] = []
    public var isWifi7Enabled: Bool = true

    public init(ssid: String? = nil, preSharedKey: String? = nil) {
        self.ssid = ssid
        self.preSharedKey = preSharedKey
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        networkId = try reader.readInt32()
        status = try reader.readInt32()
        networkSelectionStatus = try NetworkSelectionStatus(from: &reader)
        ssid = try reader.readString()
        bssid = try reader.readString()
        apBand = try reader.readInt32()
        apChannel = try reader.readInt32()
        fqdn = try reader.readString()
        providerFriendlyName = try reader.readString()
        isHomeProviderNetwork = try reader.readInt32() != 0
        roamingConsortiumIds = try (0 ..< max(try reader.readInt32(), 0)).map { _ in try reader.readInt64() }
        preSharedKey = try reader.readString()
        wepKeys = try (0 ..< 4).map { _ in try reader.readString() }
        wepTxKeyIndex = try reader.readInt32()
        priority = try reader.readInt32()
        if release >= .android12 { deletionPriority = try reader.readInt32() }
        isHiddenSsid = try reader.readInt32() != 0
        requiresPmf = try reader.readInt32() != 0
        updateIdentifier = try reader.readString()
        allowedKeyManagement = try reader.readBitSet()
        allowedProtocols = try reader.readBitSet()
        allowedAuthAlgorithms = try reader.readBitSet()
        allowedPairwiseCiphers = try reader.readBitSet()
        allowedGroupCiphers = try reader.readBitSet()
        allowedGroupManagementCiphers = try reader.readBitSet()
        allowedSuiteBCiphers = try reader.readBitSet()
        if release >= .android12 {
            securityParams = []
            for _ in 0 ..< max(try reader.readInt32(), 0) {
                if release >= .android13 {
                    if let params = try reader.readParcelable(SecurityParams.self) { securityParams.append(params) }
                } else {
                    securityParams.append(try SecurityParams(from: &reader))
                }
            }
        }
        enterpriseConfig = try reader.readParcelable(WifiEnterpriseConfig.self)
        ipConfiguration = try reader.readParcelable(IpConfiguration.self)
        dhcpServer = try reader.readString()
        defaultGatewayMacAddress = try reader.readString()
        hasValidatedInternetAccess = try reader.readInt32() != 0
        isLegacyPasspointConfig = try reader.readInt32() != 0
        isEphemeral = try reader.readInt32() != 0
        isTrusted = try reader.readInt32() != 0
        if release >= .android12 {
            isOemPaid = try reader.readInt32() != 0
            isOemPrivate = try reader.readInt32() != 0
            isCarrierMerged = try reader.readInt32() != 0
        }
        isFromWifiNetworkSuggestion = try reader.readInt32() != 0
        isFromWifiNetworkSpecifier = try reader.readInt32() != 0
        if release == .android13 { isDbsSecondaryInternet = try reader.readInt32() != 0 }
        meteredHint = try reader.readInt32() != 0
        if release >= .android13 { isRepeaterEnabled = try reader.readBool() }
        meteredOverride = try reader.readInt32()
        usesExternalScores = try reader.readInt32() != 0
        creatorUid = try reader.readInt32()
        lastConnectUid = try reader.readInt32()
        lastUpdateUid = try reader.readInt32()
        creatorName = try reader.readString()
        lastUpdateName = try reader.readString()
        numScorerOverride = try reader.readInt32()
        numScorerOverrideAndSwitchedNetwork = try reader.readInt32()
        numAssociation = try reader.readInt32()
        allowsAutojoin = try reader.readBool()
        numNoInternetAccessReports = try reader.readInt32()
        isNoInternetAccessExpected = try reader.readInt32() != 0
        isShared = try reader.readInt32() != 0
        passpointManagementObjectTree = try reader.readString()
        recentFailureAssociationStatus = try reader.readInt32()
        if release >= .android12 { recentFailureLastUpdateTimeSinceBootMillis = try reader.readInt64() }
        randomizedMacAddress = try reader.readParcelable(MacAddress.self)
        macRandomizationSetting = try reader.readInt32()
        if release >= .android15 { isSendDhcpHostnameEnabled = try reader.readBool() }
        isOsu = try reader.readInt32() != 0
        randomizedMacExpirationTimeMs = try reader.readInt64()
        if release >= .android12 { randomizedMacLastModifiedTimeMs = try reader.readInt64() }
        carrierId = try reader.readInt32()
        passpointUniqueId = try reader.readString()
        guard release >= .android12 else { return }
        subscriptionId = try reader.readInt32()
        guard release >= .android13 else { return }
        isRestricted = try reader.readBool()
        subscriptionGroup = try reader.readParcelable(ParcelUuid.self)
        bssidAllowlist = try reader.readParcelableList(MacAddress.self)
        isDppConfigurator = try reader.readBool()
        dppPrivateEcKey = try reader.readBytes() ?? []
        dppConnector = try reader.readBytes() ?? []
        dppCSignKey = try reader.readBytes() ?? []
        dppNetAccessKey = try reader.readBytes() ?? []
        guard release >= .android14 else { return }
        isCurrentlyConnected = try reader.readBool()
        isUserSelected = try reader.readBool()
        hasPreSharedKeyChanged = try reader.readBool()
        encryptedPreSharedKey = try reader.readBytes() ?? []
        encryptedPreSharedKeyIv = try reader.readBytes() ?? []
        guard release >= .android15 else { return }
        ipProvisioningTimedOut = try reader.readBool()
        vendorData = try reader.readParcelableList(OuiKeyedData.self) ?? []
        isWifi7Enabled = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(networkId)
        parcel.append(status)
        try networkSelectionStatus.write(to: &parcel)
        parcel.appendOptionalString(ssid)
        parcel.appendOptionalString(bssid)
        parcel.append(apBand)
        parcel.append(apChannel)
        parcel.appendOptionalString(fqdn)
        parcel.appendOptionalString(providerFriendlyName)
        parcel.append(isHomeProviderNetwork)
        parcel.append(Int32(roamingConsortiumIds.count))
        for id in roamingConsortiumIds { parcel.append(id) }
        parcel.appendOptionalString(preSharedKey)
        for index in 0 ..< 4 { parcel.appendOptionalString(index < wepKeys.count ? wepKeys[index] : nil) }
        parcel.append(wepTxKeyIndex)
        parcel.append(priority)
        if release >= .android12 { parcel.append(deletionPriority) }
        parcel.append(isHiddenSsid)
        parcel.append(requiresPmf)
        parcel.appendOptionalString(updateIdentifier)
        parcel.appendBitSet(allowedKeyManagement)
        parcel.appendBitSet(allowedProtocols)
        parcel.appendBitSet(allowedAuthAlgorithms)
        parcel.appendBitSet(allowedPairwiseCiphers)
        parcel.appendBitSet(allowedGroupCiphers)
        parcel.appendBitSet(allowedGroupManagementCiphers)
        parcel.appendBitSet(allowedSuiteBCiphers)
        if release >= .android12 {
            parcel.append(Int32(securityParams.count))
            for params in securityParams {
                if release >= .android13 { try parcel.appendParcelable(params) } else { try params.write(to: &parcel) }
            }
        }
        try parcel.appendParcelable(enterpriseConfig)
        try parcel.appendParcelable(ipConfiguration)
        parcel.appendOptionalString(dhcpServer)
        parcel.appendOptionalString(defaultGatewayMacAddress)
        parcel.append(hasValidatedInternetAccess)
        parcel.append(isLegacyPasspointConfig)
        parcel.append(isEphemeral)
        parcel.append(isTrusted)
        if release >= .android12 {
            parcel.append(isOemPaid)
            parcel.append(isOemPrivate)
            parcel.append(isCarrierMerged)
        }
        parcel.append(isFromWifiNetworkSuggestion)
        parcel.append(isFromWifiNetworkSpecifier)
        if release == .android13 { parcel.append(isDbsSecondaryInternet) }
        parcel.append(meteredHint)
        if release >= .android13 { parcel.append(isRepeaterEnabled) }
        parcel.append(meteredOverride)
        parcel.append(usesExternalScores)
        parcel.append(creatorUid)
        parcel.append(lastConnectUid)
        parcel.append(lastUpdateUid)
        parcel.appendOptionalString(creatorName)
        parcel.appendOptionalString(lastUpdateName)
        parcel.append(numScorerOverride)
        parcel.append(numScorerOverrideAndSwitchedNetwork)
        parcel.append(numAssociation)
        parcel.append(allowsAutojoin)
        parcel.append(numNoInternetAccessReports)
        parcel.append(isNoInternetAccessExpected)
        parcel.append(isShared)
        parcel.appendOptionalString(passpointManagementObjectTree)
        parcel.append(recentFailureAssociationStatus)
        if release >= .android12 { parcel.append(recentFailureLastUpdateTimeSinceBootMillis) }
        try parcel.appendParcelable(randomizedMacAddress)
        parcel.append(macRandomizationSetting)
        if release >= .android15 { parcel.append(isSendDhcpHostnameEnabled) }
        parcel.append(isOsu)
        parcel.append(randomizedMacExpirationTimeMs)
        if release >= .android12 { parcel.append(randomizedMacLastModifiedTimeMs) }
        parcel.append(carrierId)
        parcel.appendOptionalString(passpointUniqueId)
        guard release >= .android12 else { return }
        parcel.append(subscriptionId)
        guard release >= .android13 else { return }
        parcel.append(isRestricted)
        try parcel.appendParcelable(subscriptionGroup)
        try parcel.appendParcelableList(bssidAllowlist)
        parcel.append(isDppConfigurator)
        parcel.append(bytes: dppPrivateEcKey)
        parcel.append(bytes: dppConnector)
        parcel.append(bytes: dppCSignKey)
        parcel.append(bytes: dppNetAccessKey)
        guard release >= .android14 else { return }
        parcel.append(isCurrentlyConnected)
        parcel.append(isUserSelected)
        parcel.append(hasPreSharedKeyChanged)
        parcel.append(bytes: encryptedPreSharedKey)
        parcel.append(bytes: encryptedPreSharedKeyIv)
        guard release >= .android15 else { return }
        parcel.append(ipProvisioningTimedOut)
        try parcel.appendParcelableList(vendorData)
        parcel.append(isWifi7Enabled)
    }
}
