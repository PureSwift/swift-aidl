import Binder

/// `android.net.wifi.hotspot2.PasspointConfiguration`: a subscription to a
/// provider's Wi-Fi networks.
///
/// Matches `PasspointConfiguration.writeToParcel` for
/// ``AndroidRelease/current``. Numbers that are not set are the least that
/// their type can hold.
public struct PasspointConfiguration: BinderParcelable, Hashable, Sendable {

    public var homeSp: HomeSp?
    public var credential: Credential?
    public var policy: Policy?
    public var subscriptionUpdate: UpdateParameter?

    /// The SHA-256 fingerprint of the certificate at each URL.
    public var trustRootCertificates: [String: [UInt8]]?

    public var updateIdentifier: Int32 = .min
    public var credentialPriority: Int32 = .min
    public var subscriptionCreationTimeMillis: Int64 = .min
    public var subscriptionExpirationTimeMillis: Int64 = .min
    public var subscriptionType: String?
    public var usageLimitPeriodMinutes: Int64 = .min
    public var usageLimitStartTimeMillis: Int64 = .min
    public var usageLimitDataMegabytes: Int64 = .min
    public var usageLimitTimeMinutes: Int64 = .min
    public var aaaServerTrustedNames: [String]?

    /// By language.
    public var serviceFriendlyNames: [String: String]?

    public var carrierId: Int32 = -1
    public var isAutojoinEnabled = true
    public var isMacRandomizationEnabled = true

    /// Android 12 and later.
    public var isNonPersistentMacRandomizationEnabled = false

    /// `WifiConfiguration.METERED_OVERRIDE_*`.
    public var meteredOverride: Int32 = 0

    /// Android 12 and later.
    public var subscriptionId: Int32 = -1

    /// Android 12 and later.
    public var isCarrierMerged = false

    /// Android 12 and later.
    public var isOemPaid = false

    /// Android 12 and later.
    public var isOemPrivate = false

    /// Android 12 and later.
    public var decoratedIdentityPrefix: String?

    /// Android 13 and later.
    public var subscriptionGroup: ParcelUuid?

    public init(homeSp: HomeSp?, credential: Credential?) {
        self.homeSp = homeSp
        self.credential = credential
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        homeSp = try reader.readParcelable(HomeSp.self)
        credential = try reader.readParcelable(Credential.self)
        policy = try reader.readParcelable(Policy.self)
        subscriptionUpdate = try reader.readParcelable(UpdateParameter.self)
        trustRootCertificates = try Self.readFingerprints(from: &reader)
        updateIdentifier = try reader.readInt32()
        credentialPriority = try reader.readInt32()
        subscriptionCreationTimeMillis = try reader.readInt64()
        subscriptionExpirationTimeMillis = try reader.readInt64()
        subscriptionType = try reader.readString()
        usageLimitPeriodMinutes = try reader.readInt64()
        usageLimitStartTimeMillis = try reader.readInt64()
        usageLimitDataMegabytes = try reader.readInt64()
        usageLimitTimeMinutes = try reader.readInt64()
        aaaServerTrustedNames = try reader.readStringArray()?.compactMap { $0 }
        serviceFriendlyNames = try reader.readNames(key: "serviceFriendlyNames")
        carrierId = try reader.readInt32()
        isAutojoinEnabled = try reader.readBool()
        isMacRandomizationEnabled = try reader.readBool()
        if release >= .android12 { isNonPersistentMacRandomizationEnabled = try reader.readBool() }
        meteredOverride = try reader.readInt32()
        if release >= .android12 {
            subscriptionId = try reader.readInt32()
            isCarrierMerged = try reader.readBool()
            isOemPaid = try reader.readBool()
            isOemPrivate = try reader.readBool()
            decoratedIdentityPrefix = try reader.readString()
        }
        if release >= .android13 { subscriptionGroup = try reader.readParcelable(ParcelUuid.self) }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try parcel.appendParcelable(homeSp)
        try parcel.appendParcelable(credential)
        try parcel.appendParcelable(policy)
        try parcel.appendParcelable(subscriptionUpdate)
        Self.write(trustRootCertificates, to: &parcel)
        parcel.append(updateIdentifier)
        parcel.append(credentialPriority)
        parcel.append(subscriptionCreationTimeMillis)
        parcel.append(subscriptionExpirationTimeMillis)
        parcel.appendOptionalString(subscriptionType)
        parcel.append(usageLimitPeriodMinutes)
        parcel.append(usageLimitStartTimeMillis)
        parcel.append(usageLimitDataMegabytes)
        parcel.append(usageLimitTimeMinutes)
        parcel.appendStringArray(aaaServerTrustedNames)
        try parcel.appendNames(serviceFriendlyNames, key: "serviceFriendlyNames")
        parcel.append(carrierId)
        parcel.append(isAutojoinEnabled)
        parcel.append(isMacRandomizationEnabled)
        if release >= .android12 { parcel.append(isNonPersistentMacRandomizationEnabled) }
        parcel.append(meteredOverride)
        if release >= .android12 {
            parcel.append(subscriptionId)
            parcel.append(isCarrierMerged)
            parcel.append(isOemPaid)
            parcel.append(isOemPrivate)
            parcel.appendOptionalString(decoratedIdentityPrefix)
        }
        if release >= .android13 { try parcel.appendParcelable(subscriptionGroup) }
    }

    /// A count, or `-1` for null, then each URL and fingerprint.
    private static func write(_ certificates: [String: [UInt8]]?, to parcel: inout Parcel) {
        parcel.append(Int32(certificates?.count ?? -1))
        for (url, fingerprint) in certificates?.sorted(by: { $0.key < $1.key }) ?? [] {
            parcel.append(url)
            parcel.append(bytes: fingerprint)
        }
    }

    private static func readFingerprints(from reader: inout Parcel.Reader) throws -> [String: [UInt8]]? {
        try reader.readArray { (try $0.readString() ?? "", try $0.readBytes() ?? []) }
            .map { Dictionary($0, uniquingKeysWith: { $1 }) }
    }
}

extension PasspointConfiguration {

    /// `android.net.wifi.hotspot2.pps.HomeSp`: the provider of the subscription.
    ///
    /// Matches `HomeSp.writeToParcel`, unchanged from Android 11 through 16.
    public struct HomeSp: JavaParcelable, Hashable {

        public static var javaClassName: String { "android.net.wifi.hotspot2.pps.HomeSp" }

        public var fqdn: String?
        public var friendlyName: String?
        public var iconUrl: String?

        /// The HESSID for each SSID of the provider's own networks, or `-1` for
        /// any.
        public var homeNetworkIds: [String: Int64]?

        /// Organization identifiers that a home network has all of.
        public var matchAllOis: [Int64]?

        /// Organization identifiers that a home network has any of.
        public var matchAnyOis: [Int64]?

        /// The domains of providers that also count as home.
        public var otherHomePartners: [String]?

        /// Organization identifiers to roam on.
        public var roamingConsortiumOis: [Int64]?

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            fqdn = try reader.readString()
            friendlyName = try reader.readString()
            iconUrl = try reader.readString()
            homeNetworkIds = try Self.readNetworkIds(from: &reader)
            matchAllOis = try reader.readInt64Array()
            matchAnyOis = try reader.readInt64Array()
            otherHomePartners = try reader.readStringArray()?.compactMap { $0 }
            roamingConsortiumOis = try reader.readInt64Array()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendOptionalString(fqdn)
            parcel.appendOptionalString(friendlyName)
            parcel.appendOptionalString(iconUrl)
            Self.write(homeNetworkIds, to: &parcel)
            parcel.appendInt64Array(matchAllOis)
            parcel.appendInt64Array(matchAnyOis)
            parcel.appendStringArray(otherHomePartners)
            parcel.appendInt64Array(roamingConsortiumOis)
        }

        /// A count, or `-1` for null, then each SSID and HESSID.
        private static func write(_ ids: [String: Int64]?, to parcel: inout Parcel) {
            parcel.append(Int32(ids?.count ?? -1))
            for (ssid, hessid) in ids?.sorted(by: { $0.key < $1.key }) ?? [] {
                parcel.append(ssid)
                parcel.append(hessid)
            }
        }

        private static func readNetworkIds(from reader: inout Parcel.Reader) throws -> [String: Int64]? {
            try reader.readArray { (try $0.readString() ?? "", try $0.readInt64()) }
                .map { Dictionary($0, uniquingKeysWith: { $1 }) }
        }
    }

    /// `android.net.wifi.hotspot2.pps.Credential`: how to sign in, with one of
    /// the three kinds.
    ///
    /// Matches `Credential.writeToParcel` for ``AndroidRelease/current``.
    /// Certificates are X.509, encoded as DER.
    public struct Credential: JavaParcelable, Hashable {

        public static var javaClassName: String { "android.net.wifi.hotspot2.pps.Credential" }

        public var creationTimeMillis: Int64 = .min
        public var expirationTimeMillis: Int64 = .min
        public var realm: String?
        public var checksServerCertificateStatus = false
        public var userCredential: UserCredential?
        public var certificateCredential: CertificateCredential?
        public var simCredential: SimCredential?
        public var caCertificates: [[UInt8]] = []
        public var clientCertificateChain: [[UInt8]] = []
        public var clientPrivateKey: PrivateKey?

        /// `WifiEnterpriseConfig.TLS_*`. Android 14 and later.
        public var minimumTlsVersion: Int32 = 0

        public init() {}

        /// `Credential.UserCredential`: a name and password.
        public struct UserCredential: JavaParcelable, Hashable {

            public static var javaClassName: String { "android.net.wifi.hotspot2.pps.Credential$UserCredential" }

            public var username: String?

            /// Encoded as Base64.
            public var password: String?

            public var isMachineManaged = false
            public var softTokenApp: String?
            public var isAbleToShare = false
            public var eapType: Int32 = .min

            /// `PAP`, `MS-CHAP` or `MS-CHAP-V2`.
            public var nonEapInnerMethod: String?

            public init() {}

            public init(from reader: inout Parcel.Reader) throws {
                username = try reader.readString()
                password = try reader.readString()
                isMachineManaged = try reader.readBool()
                softTokenApp = try reader.readString()
                isAbleToShare = try reader.readBool()
                eapType = try reader.readInt32()
                nonEapInnerMethod = try reader.readString()
            }

            public func write(to parcel: inout Parcel) throws {
                parcel.appendOptionalString(username)
                parcel.appendOptionalString(password)
                parcel.append(isMachineManaged)
                parcel.appendOptionalString(softTokenApp)
                parcel.append(isAbleToShare)
                parcel.append(eapType)
                parcel.appendOptionalString(nonEapInnerMethod)
            }
        }

        /// `Credential.CertificateCredential`: which client certificate to use.
        public struct CertificateCredential: JavaParcelable, Hashable {

            public static var javaClassName: String { "android.net.wifi.hotspot2.pps.Credential$CertificateCredential" }

            /// `x509v3`.
            public var certificateType: String?

            public var certificateSha256Fingerprint: [UInt8]?

            public init() {}

            public init(from reader: inout Parcel.Reader) throws {
                certificateType = try reader.readString()
                certificateSha256Fingerprint = try reader.readBytes()
            }

            public func write(to parcel: inout Parcel) throws {
                parcel.appendOptionalString(certificateType)
                parcel.appendByteArray(certificateSha256Fingerprint)
            }
        }

        /// `Credential.SimCredential`: which SIM to use.
        public struct SimCredential: JavaParcelable, Hashable {

            public static var javaClassName: String { "android.net.wifi.hotspot2.pps.Credential$SimCredential" }

            /// Can end with `*`.
            public var imsi: String?

            public var eapType: Int32 = .min

            public init() {}

            public init(from reader: inout Parcel.Reader) throws {
                imsi = try reader.readString()
                eapType = try reader.readInt32()
            }

            public func write(to parcel: inout Parcel) throws {
                parcel.appendOptionalString(imsi)
                parcel.append(eapType)
            }
        }

        /// A `java.security.PrivateKey`, as `ParcelUtil.writePrivateKey` writes it.
        public struct PrivateKey: Hashable, Sendable {

            /// Such as `RSA` or `EC`.
            public var algorithm: String

            /// The key as PKCS #8, encoded as DER.
            public var encoded: [UInt8]

            public init(algorithm: String, encoded: [UInt8]) {
                self.algorithm = algorithm
                self.encoded = encoded
            }

            /// The algorithm, or null for no key, and then the key.
            fileprivate static func write(_ key: Self?, to parcel: inout Parcel) {
                parcel.appendOptionalString(key?.algorithm)
                if let key { parcel.append(bytes: key.encoded) }
            }

            fileprivate static func read(from reader: inout Parcel.Reader) throws -> Self? {
                guard let algorithm = try reader.readString() else { return nil }
                return Self(algorithm: algorithm, encoded: try reader.readBytes() ?? [])
            }
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            creationTimeMillis = try reader.readInt64()
            expirationTimeMillis = try reader.readInt64()
            realm = try reader.readString()
            checksServerCertificateStatus = try reader.readBool()
            userCredential = try reader.readParcelable(UserCredential.self)
            certificateCredential = try reader.readParcelable(CertificateCredential.self)
            simCredential = try reader.readParcelable(SimCredential.self)
            caCertificates = try reader.readArray { try $0.readBytes() ?? [] } ?? []
            clientCertificateChain = try reader.readArray { try $0.readBytes() ?? [] } ?? []
            clientPrivateKey = try PrivateKey.read(from: &reader)
            if release >= .android14 { minimumTlsVersion = try reader.readInt32() }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(creationTimeMillis)
            parcel.append(expirationTimeMillis)
            parcel.appendOptionalString(realm)
            parcel.append(checksServerCertificateStatus)
            try parcel.appendParcelable(userCredential)
            try parcel.appendParcelable(certificateCredential)
            try parcel.appendParcelable(simCredential)
            parcel.append(Int32(caCertificates.count))
            for certificate in caCertificates { parcel.append(bytes: certificate) }
            parcel.append(Int32(clientCertificateChain.count))
            for certificate in clientCertificateChain { parcel.append(bytes: certificate) }
            PrivateKey.write(clientPrivateKey, to: &parcel)
            if release >= .android14 { parcel.append(minimumTlsVersion) }
        }
    }

    /// `android.net.wifi.hotspot2.pps.Policy`: which networks to use.
    ///
    /// Matches `Policy.writeToParcel`, unchanged from Android 11 through 16.
    public struct Policy: JavaParcelable, Hashable {

        public static var javaClassName: String { "android.net.wifi.hotspot2.pps.Policy" }

        /// In Kbps, as are the next three.
        public var minHomeDownlinkBandwidth: Int64 = .min

        public var minHomeUplinkBandwidth: Int64 = .min
        public var minRoamingDownlinkBandwidth: Int64 = .min
        public var minRoamingUplinkBandwidth: Int64 = .min
        public var excludedSsids: [String]?

        /// Port numbers, separated by commas, for each IP protocol.
        public var requiredPorts: [Int32: String]?

        /// From `0` to `255`.
        public var maximumBssLoad: Int32 = .min

        public var preferredRoamingPartners: [RoamingPartner]?
        public var policyUpdate: UpdateParameter?

        public init() {}

        /// `Policy.RoamingPartner`: another provider, and how much to prefer it.
        public struct RoamingPartner: JavaParcelable, Hashable {

            public static var javaClassName: String { "android.net.wifi.hotspot2.pps.Policy$RoamingPartner" }

            public var fqdn: String?
            public var isFqdnExactMatch = false
            public var priority: Int32 = .min

            /// Such as `US,JP`, or `*` for all.
            public var countries: String?

            public init() {}

            public init(from reader: inout Parcel.Reader) throws {
                fqdn = try reader.readString()
                isFqdnExactMatch = try reader.readBool()
                priority = try reader.readInt32()
                countries = try reader.readString()
            }

            public func write(to parcel: inout Parcel) throws {
                parcel.appendOptionalString(fqdn)
                parcel.append(isFqdnExactMatch)
                parcel.append(priority)
                parcel.appendOptionalString(countries)
            }
        }

        public init(from reader: inout Parcel.Reader) throws {
            minHomeDownlinkBandwidth = try reader.readInt64()
            minHomeUplinkBandwidth = try reader.readInt64()
            minRoamingDownlinkBandwidth = try reader.readInt64()
            minRoamingUplinkBandwidth = try reader.readInt64()
            excludedSsids = try reader.readStringArray()?.compactMap { $0 }
            requiredPorts = try Self.readPorts(from: &reader)
            maximumBssLoad = try reader.readInt32()
            preferredRoamingPartners = try reader.readParcelableArray(RoamingPartner.self)
            policyUpdate = try reader.readParcelable(UpdateParameter.self)
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(minHomeDownlinkBandwidth)
            parcel.append(minHomeUplinkBandwidth)
            parcel.append(minRoamingDownlinkBandwidth)
            parcel.append(minRoamingUplinkBandwidth)
            parcel.appendStringArray(excludedSsids)
            Self.write(requiredPorts, to: &parcel)
            parcel.append(maximumBssLoad)
            try parcel.appendParcelableArray(preferredRoamingPartners)
            try parcel.appendParcelable(policyUpdate)
        }

        /// A count, or `-1` for null, then each protocol and its ports.
        private static func write(_ ports: [Int32: String]?, to parcel: inout Parcel) {
            parcel.append(Int32(ports?.count ?? -1))
            for (networkProtocol, numbers) in ports?.sorted(by: { $0.key < $1.key }) ?? [] {
                parcel.append(networkProtocol)
                parcel.append(numbers)
            }
        }

        private static func readPorts(from reader: inout Parcel.Reader) throws -> [Int32: String]? {
            try reader.readArray { (try $0.readInt32(), try $0.readString() ?? "") }
                .map { Dictionary($0, uniquingKeysWith: { $1 }) }
        }
    }

    /// `android.net.wifi.hotspot2.pps.UpdateParameter`: where to get a newer
    /// subscription or policy.
    ///
    /// Matches `UpdateParameter.writeToParcel`, unchanged from Android 11 through
    /// 16.
    public struct UpdateParameter: JavaParcelable, Hashable {

        public static var javaClassName: String { "android.net.wifi.hotspot2.pps.UpdateParameter" }

        /// `UPDATE_CHECK_INTERVAL_NEVER` is `0xFFFFFFFF`.
        public var updateIntervalMinutes: Int64 = .min

        /// `OMA-DM-ClientInitiated` or `SSP-ClientInitiated`.
        public var updateMethod: String?

        /// `HomeSP`, `RoamingPartner` or `Unrestricted`.
        public var restriction: String?

        public var serverUri: String?
        public var username: String?
        public var base64EncodedPassword: String?
        public var trustRootCertUrl: String?
        public var trustRootCertSha256Fingerprint: [UInt8]?

        /// X.509, encoded as DER.
        public var caCertificate: [UInt8]?

        public init() {}

        public init(from reader: inout Parcel.Reader) throws {
            updateIntervalMinutes = try reader.readInt64()
            updateMethod = try reader.readString()
            restriction = try reader.readString()
            serverUri = try reader.readString()
            username = try reader.readString()
            base64EncodedPassword = try reader.readString()
            trustRootCertUrl = try reader.readString()
            trustRootCertSha256Fingerprint = try reader.readBytes()
            caCertificate = try reader.readBytes()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(updateIntervalMinutes)
            parcel.appendOptionalString(updateMethod)
            parcel.appendOptionalString(restriction)
            parcel.appendOptionalString(serverUri)
            parcel.appendOptionalString(username)
            parcel.appendOptionalString(base64EncodedPassword)
            parcel.appendOptionalString(trustRootCertUrl)
            parcel.appendByteArray(trustRootCertSha256Fingerprint)
            parcel.appendByteArray(caCertificate)
        }
    }
}

extension Parcel {

    /// A `Bundle` with a map of names, as Java's `putSerializable` of a
    /// `HashMap` writes it: as a map, not in serialized form.
    mutating func appendNames(_ names: [String: String]?, key: String) throws {
        var value = Bundle.Value.null
        if let names {
            var map = Parcel()
            try Map(names.mapValues { .string($0) }).write(to: &map)
            value = .lengthPrefixed(type: Bundle.Value.mapType, bytes: map.bytes)
        }
        try appendBundle(Bundle([key: value]))
    }
}

extension Parcel.Reader {

    /// The map that ``Parcel/appendNames(_:key:)`` writes.
    mutating func readNames(key: String) throws -> [String: String]? {
        guard case let .lengthPrefixed(Bundle.Value.mapType, bytes)? = try readBundle()?[key] else { return nil }
        var reader = Parcel(bytes: bytes).reader()
        var names = [String: String]()
        for entry in try Map.read(from: &reader)?.entries ?? [] {
            guard case let .string(language) = entry.key, case let .string(name) = entry.value else {
                throw ParcelableClassError(expected: "java.lang.String", actual: "\(entry.value)")
            }
            names[language] = name
        }
        return names
    }
}
