import Binder
import Testing
@testable import AndroidFramework

/// Network policy and VPN parcelables, and the search and widget info, against
/// their Java `writeToParcel` layouts.
@Suite struct NetworkPolicyVpnTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on release: AndroidRelease = .android16, expected: (inout Parcel) throws -> Void
    ) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in
            var expectedParcel = Parcel()
            try expected(&expectedParcel)
            var parcel = Parcel()
            try value.write(to: &parcel)
            #expect(parcel == expectedParcel, "\(T.self) on \(release)")
            var reader = parcel.reader()
            #expect(try T(from: &reader) == value, "\(T.self) on \(release)")
            #expect(reader.isAtEnd)
        }
    }

    private static func ints(_ values: [Int32], to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func strings(_ values: [String?], to parcel: inout Parcel) {
        for value in values { parcel.appendOptionalString(value) }
    }

    private static let route = RouteInfo(
        destination: IpPrefix(address: [10, 0, 0, 0], prefixLength: 8), gateway: [10, 0, 0, 1], interfaceName: "tun0",
        mtu: 1_400
    )

    private static func appendRoute(to parcel: inout Parcel) {
        parcel.append("android.net.IpPrefix"); parcel.append(bytes: [10, 0, 0, 0]); parcel.append(Int32(8))
        parcel.append(bytes: [10, 0, 0, 1]); parcel.append("tun0"); ints([1, 1_400], to: &parcel)
    }

    @Test func routeInfo() throws {
        for release: AndroidRelease in [.android11, .android16] {
            try Self.check(Self.route, on: release) { Self.appendRoute(to: &$0) }
        }
    }

    @Test func networkTemplateAcrossReleases() throws {
        var template = NetworkTemplate(
            matchRule: 4, subscriberId: "310", matchSubscriberIds: ["310", "311"], matchWifiNetworkKeys: ["home"],
            metered: 1, roaming: 0, defaultNetwork: -1, ratType: 13
        )
        try Self.check(template, on: .android11) {
            $0.append(Int32(4)); $0.append("310"); $0.append(Int32(2)); Self.strings(["310", "311", "home"], to: &$0)
            Self.ints([1, 0, -1, 13], to: &$0)
        }
        template.oemManaged = -2
        template.subscriberIdMatchRule = 1
        try Self.check(template, on: .android12) {
            $0.append(Int32(4)); $0.append("310"); $0.append(Int32(2)); Self.strings(["310", "311", "home"], to: &$0)
            Self.ints([1, 0, -1, 13, -2, 1], to: &$0)
        }
        template.matchWifiNetworkKeys = ["home", "work"]
        try Self.check(template, on: .android13) {
            $0.append(Int32(4)); $0.append("310"); $0.append(Int32(2)); Self.strings(["310", "311"], to: &$0)
            $0.append(Int32(2)); Self.strings(["home", "work"], to: &$0)
            Self.ints([1, 0, -1, 13, -2, 1], to: &$0)
        }
        let many = template
        AndroidRelease.$scoped.withValue(.android12) {
            var parcel = Parcel()
            #expect(throws: NetworkTemplateError.tooManyWifiNetworks(2)) { try many.write(to: &parcel) }
        }
        template.subscriberId = nil
        template.subscriberIdMatchRule = 0
        for release: AndroidRelease in [.android14, .android16] {
            try Self.check(template, on: release) {
                Self.ints([4, 2], to: &$0); Self.strings(["310", "311"], to: &$0)
                $0.append(Int32(2)); Self.strings(["home", "work"], to: &$0)
                Self.ints([1, 0, -1, 13, -2], to: &$0)
            }
        }
    }

    @Test func networkTemplateWithoutWifiNetwork() throws {
        try Self.check(NetworkTemplate(matchRule: 1), on: .android11) {
            $0.append(Int32(1)); $0.appendNullString(); $0.append(Int32(0)); $0.appendNullString()
            Self.ints([-1, -1, -1, -1], to: &$0)
        }
    }

    @Test func networkPolicy() throws {
        let template = NetworkTemplate(matchRule: 1)
        let cycle = RecurrenceRule(start: "2024-01-01T00:00Z[UTC]", period: "P1M")
        let policy = NetworkPolicy(template: template, cycleRule: cycle, warningBytes: 100, limitBytes: 200, isInferred: true)
        for release: AndroidRelease in [.android11, .android16] {
            try Self.check(policy, on: release) {
                $0.append("android.net.NetworkTemplate"); try template.write(to: &$0)
                $0.append("android.util.RecurrenceRule"); try cycle.write(to: &$0)
                for value: Int64 in [100, 200, -1, -1, -1] { $0.append(value) }
                Self.ints([1, 1], to: &$0)
            }
        }
    }

    @Test func vpnConfigAcrossReleases() throws {
        let intent = BinderStub(descriptor: "android.content.IIntentSender")
        let address = LinkAddress(address: [10, 0, 0, 2], prefixLength: 24)
        let proxy = ProxyInfo(host: "proxy", port: 8_080)
        var config = VpnConfig(
            user: "com.example", interfaceName: "tun0", session: "Work", mtu: 1_500, addresses: [address],
            routes: [Self.route], dnsServers: ["10.0.0.1"], allowedApplications: ["com.example.mail"],
            configureIntent: PendingIntent(target: intent), startTime: 9, isBlocking: true, allowsIPv4: true,
            underlyingNetworks: [Network(netId: 100)], proxyInfo: proxy
        )
        func expect(flags: [Int32]) -> (inout Parcel) throws -> Void {
            {
                Self.strings(["com.example", "tun0", "Work"], to: &$0)
                Self.ints([1_500, 1, 1], to: &$0); try address.write(to: &$0)
                Self.ints([1, 1], to: &$0); Self.appendRoute(to: &$0)
                $0.append(Int32(1)); $0.append("10.0.0.1"); $0.append(Int32(-1))
                $0.append(Int32(1)); $0.append("com.example.mail"); $0.append(Int32(-1))
                $0.append("android.app.PendingIntent"); $0.appendStrongBinder(intent)
                $0.append(Int64(9)); Self.ints(flags, to: &$0)
                Self.ints([1, 1, 100], to: &$0)
                $0.append("android.net.ProxyInfo"); try proxy.write(to: &$0)
            }
        }
        for release: AndroidRelease in [.android11, .android12] {
            try Self.check(config, on: release, expected: expect(flags: [0, 1, 0, 1, 0, 1]))
        }
        config.excludesLocalRoutes = true
        for release: AndroidRelease in [.android13, .android16] {
            try Self.check(config, on: release, expected: expect(flags: [0, 1, 0, 1, 0, 1, 0, 1]))
        }
    }

    @Test func vpnProfileAcrossReleases() throws {
        var profile = VpnProfile(
            key: "VPN_1", name: "Work", type: 7, server: "vpn.example.com", username: "ada", usesMppe: false,
            ipsecIdentifier: "ada@example.com", ipsecSecret: "test", allowedAlgorithms: ["hmac(sha256)"],
            isBypassable: true
        )
        func appendHead(to parcel: inout Parcel) {
            Self.strings(["VPN_1", "Work"], to: &parcel); parcel.append(Int32(7))
            Self.strings(["vpn.example.com", "ada", "", "", "", ""], to: &parcel); parcel.append(Int32(0))
            Self.strings(["", "ada@example.com", "test", "", "", ""], to: &parcel); parcel.append(Int32(0))
            parcel.appendNullString()
            Self.ints([1, 0], to: &parcel); parcel.append("hmac(sha256)")
            Self.ints([1, 0, 1_360, 0, 0], to: &parcel)
        }
        for release: AndroidRelease in [.android11, .android12] {
            try Self.check(profile, on: release) { appendHead(to: &$0) }
        }
        let params = PersistableBundle(["type": .int(1)])
        profile.excludesLocalRoutes = true
        profile.ikeTunnelConnectionParams = params
        try Self.check(profile, on: .android13) {
            appendHead(to: &$0); Self.ints([1, 0], to: &$0)
            $0.append("android.os.PersistableBundle"); try params.write(to: &$0)
        }
        profile.isAutomaticIPVersionSelectionEnabled = true
        for release: AndroidRelease in [.android14, .android16] {
            try Self.check(profile, on: release) {
                appendHead(to: &$0); Self.ints([1, 0], to: &$0)
                $0.append("android.os.PersistableBundle"); try params.write(to: &$0)
                Self.ints([0, 1], to: &$0)
            }
        }
    }

    @Test func searchableInfo() throws {
        let key = SearchableInfo.ActionKey(keyCode: 5, queryActionMessage: "call")
        let info = SearchableInfo(
            labelResource: 1, searchActivity: ComponentName(packageName: "com.example", className: ".Search"),
            hintResource: 2, searchMode: 3, iconResource: 4, searchButtonTextResource: 5, isIncludedInGlobalSearch: true,
            settingsDescriptionResource: 6, suggestAuthority: "com.example.suggest", suggestThreshold: 7,
            actionKeys: [key], suggestPackage: "com.example", voiceSearchMode: 8, voiceMaxResults: 9
        )
        for release: AndroidRelease in [.android11, .android16] {
            try Self.check(info, on: release) {
                $0.append(Int32(1)); Self.strings(["com.example", ".Search"], to: &$0)
                Self.ints([2, 3, 4, 5, 1, 2, 1, 0, 0, 6], to: &$0)
                Self.strings(["com.example.suggest", nil, nil, nil, nil], to: &$0)
                Self.ints([7, 1, 5], to: &$0); Self.strings(["call", nil, nil], to: &$0)
                $0.append("com.example"); Self.ints([8, 0, 0, 0, 9], to: &$0)
            }
        }
    }

    @Test func appWidgetProviderInfoAcrossReleases() throws {
        let provider = ComponentName(packageName: "com.example", className: ".Clock")
        let activity = ActivityInfo()
        var info = AppWidgetProviderInfo(
            provider: provider, minWidth: 1, minHeight: 2, minResizeWidth: 3, minResizeHeight: 4, updatePeriodMillis: 5,
            initialLayout: 6, initialKeyguardLayout: 7, label: "Clock", icon: 8, previewImage: 9, resizeMode: 3,
            widgetCategory: 1, providerInfo: activity, widgetFeatures: 4
        )
        func expect(
            sizes: [Int32] = [], previewLayout: [Int32] = [], tail: [Int32] = []
        ) -> (inout Parcel) throws -> Void {
            {
                $0.append(Int32(1)); Self.strings(["com.example", ".Clock"], to: &$0)
                Self.ints([1, 2, 3, 4] + sizes + [5, 6, 7, 0], to: &$0); $0.append("Clock")
                Self.ints([8, 9] + previewLayout + [-1, 3, 1, 1], to: &$0); try activity.write(to: &$0)
                Self.ints([4] + tail, to: &$0)
            }
        }
        try Self.check(info, on: .android11, expected: expect())
        info.maxResizeWidth = 10
        info.maxResizeHeight = 11
        info.targetCellWidth = 12
        info.targetCellHeight = 13
        info.previewLayout = 14
        info.descriptionResource = 15
        for release: AndroidRelease in [.android12, .android13] {
            try Self.check(info, on: release, expected: expect(sizes: [10, 11, 12, 13], previewLayout: [14], tail: [15]))
        }
        info.isExtendedFromAppWidgetProvider = true
        try Self.check(
            info, on: .android14, expected: expect(sizes: [10, 11, 12, 13], previewLayout: [14], tail: [15, 1])
        )
        info.generatedPreviewCategories = 1
        for release: AndroidRelease in [.android15, .android16] {
            try Self.check(
                info, on: release, expected: expect(sizes: [10, 11, 12, 13], previewLayout: [14], tail: [15, 1, 1])
            )
        }
    }
}
