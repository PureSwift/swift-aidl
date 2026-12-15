import Binder
import Testing
@testable import AndroidFramework

/// More parcelables that each blocked three client methods, against their
/// Java `writeToParcel` layouts.
@Suite struct MoreThreeMethodBlockerTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on release: AndroidRelease = .android16, expected: (inout Parcel) throws -> Void
    ) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in
            var expectedParcel = Parcel()
            try expected(&expectedParcel)
            var parcel = Parcel()
            try value.write(to: &parcel)
            #expect(parcel.bytes == expectedParcel.bytes, "\(T.self) on \(release)")
            var reader = parcel.reader()
            #expect(try T(from: &reader) == value, "\(T.self) on \(release)")
            #expect(reader.isAtEnd)
        }
    }

    @Test func webViewProviderInfo() throws {
        let info = WebViewProviderInfo(
            packageName: "com.google.android.webview", description: "Android System WebView",
            availableByDefault: true, signatures: [Signature([0x30, 0x82])]
        )
        try Self.check(info) {
            $0.append("com.google.android.webview"); $0.append("Android System WebView")
            $0.append(Int32(1)); $0.append(Int32(0))
            $0.append(Int32(1)); $0.append(Int32(1)); try Signature([0x30, 0x82]).write(to: &$0)
        }
        try Self.check(WebViewProviderInfo(packageName: nil, description: nil)) {
            $0.appendNullString(); $0.appendNullString(); $0.append(Int32(0)); $0.append(Int32(0)); $0.append(Int32(-1))
        }
    }

    @Test func suggestion() throws {
        let icon = Icon(.resource(packageName: "com.android.settings", id: 0x7F08_0001))
        let suggestion = Suggestion(
            id: "wifi", title: "Turn on Wi-Fi", summary: nil, icon: icon, flags: Suggestion.flagHasButton
        )
        var expected = Parcel()
        expected.append("wifi"); try expected.appendCharSequence("Turn on Wi-Fi"); try expected.appendCharSequence(nil)
        try expected.appendParcelable(icon)
        expected.append(Int32(1))
        expected.appendNullString()
        var parcel = Parcel()
        try suggestion.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        let read = try Suggestion(from: &reader)
        #expect(reader.isAtEnd)
        #expect(read.id == "wifi")
        #expect(read.title == "Turn on Wi-Fi")
        #expect(read.summary == nil)
        #expect(read.icon == icon)
        #expect(read.flags == 1)
        #expect(read.pendingIntent == nil)
    }

    @Test func adjustment() throws {
        let signals = Bundle(["key_importance": .int(3)])
        let adjustment = Adjustment(
            package: "com.example", key: "0|com.example|1|null|10123", explanation: "Quieter", signals: signals,
            user: 0, issuer: "android.ext.services"
        )
        try Self.check(adjustment) {
            $0.append(Int32(1)); $0.append("com.example")
            $0.append(Int32(1)); $0.append("0|com.example|1|null|10123")
            $0.append(Int32(1)); try $0.appendCharSequence("Quieter")
            try $0.appendBundle(signals)
            $0.append(Int32(0)); $0.append("android.ext.services")
        }
        try Self.check(Adjustment(package: nil, key: nil, user: -1)) {
            for value: Int32 in [0, 0, 0] { $0.append(value) }
            try $0.appendBundle(nil); $0.append(Int32(-1)); $0.appendNullString()
        }
    }

    @Test func wallpaperInfoAddsUnfoldTransitionInAndroid13() throws {
        let info = WallpaperInfo(
            service: ResolveInfo(), settingsActivityName: "com.example.Settings", thumbnailResource: 0x7F02_0000,
            showMetadataInPreview: true, settingsSliceUri: "content://com.example/slice"
        )
        func head(_ parcel: inout Parcel) {
            parcel.append("com.example.Settings")
            for value: Int32 in [0x7F02_0000, -1, -1, -1, -1, 1, 0] { parcel.append(value) }
            parcel.append("content://com.example/slice")
            parcel.append(Int32(0))
        }
        try Self.check(info, on: .android12) { head(&$0); try ResolveInfo().write(to: &$0) }
        try Self.check(info, on: .android12L) { head(&$0); $0.append(Int32(1)); try ResolveInfo().write(to: &$0) }
        try Self.check(info, on: .android13) { head(&$0); $0.append(Int32(1)); try ResolveInfo().write(to: &$0) }
    }

    @Test func overlayInfoAcrossReleases() throws {
        var info = OverlayInfo(
            packageName: "com.android.theme.color", targetPackageName: "android", category: "android.theme.customization.accent_color",
            baseCodePath: "/product/overlay/Accent.apk", state: .enabled, userId: 0, priority: 1, isMutable: true
        )
        func strings(_ parcel: inout Parcel, overlayName: String?? = nil) {
            parcel.append("com.android.theme.color")
            if let overlayName { parcel.appendOptionalString(overlayName) }
            parcel.append("android"); parcel.appendNullString()
            parcel.append("android.theme.customization.accent_color"); parcel.append("/product/overlay/Accent.apk")
            for value: Int32 in [3, 0, 1] { parcel.append(value) }
            parcel.append(true)
        }
        try Self.check(info, on: .android11) { strings(&$0) }
        info.overlayName = "accent"
        info.isFabricated = true
        try Self.check(info, on: .android12) { strings(&$0, overlayName: "accent"); $0.append(true) }
        info.constraints = [OverlayConstraint(type: OverlayConstraint.typeDisplayId, value: 2)]
        try Self.check(info, on: .android16) {
            strings(&$0, overlayName: "accent"); $0.append(true)
            $0.append(Int32(1)); $0.append(Int32(1)); $0.append(Int32(0)); $0.append(Int32(2))
        }
    }

    @Test func syncRequestAddsExpeditedJobInAndroid12() throws {
        let account = Account(name: "user@example.com", type: "com.google")
        var request = SyncRequest(
            account: account, authority: "com.android.contacts", extras: Bundle(["force": .bool(true)]),
            syncFlexTimeSeconds: 60, syncRunTimeSeconds: 3_600, isPeriodic: true, isExpedited: false
        )
        func head(_ parcel: inout Parcel) throws {
            try parcel.appendBundle(Bundle(["force": .bool(true)]))
            parcel.append(Int64(60)); parcel.append(Int64(3_600))
            for value: Int32 in [1, 0, 1, 0] { parcel.append(value) }
        }
        func tail(_ parcel: inout Parcel) throws {
            try parcel.appendParcelable(account); parcel.append("com.android.contacts")
        }
        try Self.check(request, on: .android11) { try head(&$0); try tail(&$0) }
        request.isScheduledAsExpeditedJob = true
        try Self.check(request, on: .android12) { try head(&$0); $0.append(Int32(1)); try tail(&$0) }
    }
}
