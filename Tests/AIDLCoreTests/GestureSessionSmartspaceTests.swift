@testable import AndroidFramework
import Binder
import Testing

/// `BackMotionEvent`, `DragEvent`, `ImeOnBackInvokedDispatcher`,
/// `InlineSuggestionsRequest`, `PackageInstaller.SessionParams`,
/// `ParcelableHandwritingGesture`, `SmartspaceTargetEvent`, `SoftApInfo` and
/// `TranslationContext`, against field lists taken from each release's Java
/// `writeToParcel`.
@Suite struct GestureSessionSmartspaceTests {

    private static func releases(from first: AndroidRelease) -> [AndroidRelease] {
        AndroidRelease.allCases.filter { $0 >= first }
    }

    /// Writes as `expected` on each release, and reads back to what writes the
    /// same, which drops what the release does not have.
    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on releases: [AndroidRelease], whole: AndroidRelease? = nil,
        sourceLocation: SourceLocation = #_sourceLocation, expected: (inout Parcel, AndroidRelease) throws -> Void
    ) throws {
        for release in releases {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expectedParcel = Parcel(), parcel = Parcel(), again = Parcel()
                try expected(&expectedParcel, release)
                try value.write(to: &parcel)
                #expect(parcel == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                var reader = expectedParcel.reader()
                let read = try T(from: &reader)
                #expect(reader.isAtEnd, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                try read.write(to: &again)
                #expect(again == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                if release == whole { #expect(read == value, sourceLocation: sourceLocation) }
            }
        }
    }

    private static func ints(_ values: Int32..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func floats(_ values: Float..., to parcel: inout Parcel) {
        for value in values { parcel.appendFloat(value) }
    }

    /// A plain `CharSequence`.
    private static func text(_ string: String?, to parcel: inout Parcel) {
        parcel.append(Int32(1))
        parcel.appendString8(string)
    }

    private static let token = BinderStub(descriptor: "token")

    // MARK: - Events

    @Test func backMotionEvent() throws {
        var event = BackMotionEvent(
            touchX: 1, touchY: 2, progress: 0.5, swipeEdge: 1,
            departingAnimationTarget: RemoteAnimationTarget(taskId: 7, mode: 1, leash: nil)
        )
        event.velocityX = 3; event.velocityY = 4; event.triggersBack = true; event.frameTimeMillis = 5
        try Self.check(event, on: Self.releases(from: .android14)) { p, release in
            Self.floats(1, 2, 0.5, to: &p)
            if release < .android16 { Self.floats(3, 4, to: &p) }
            if release >= .android15 { p.append(Int32(1)) }
            Self.ints(1, 1, to: &p)
            try RemoteAnimationTarget(taskId: 7, mode: 1, leash: nil).write(to: &p)
            if release >= .android16 { p.append(Int64(5)) }
        }
        event.velocityX = 0; event.velocityY = 0; event.departingAnimationTarget = nil
        try Self.check(event, on: [.android16], whole: .android16) { p, _ in
            Self.floats(1, 2, 0.5, to: &p); Self.ints(1, 1, 0, to: &p); p.append(Int64(5))
        }
    }

    @Test func dragEvent() throws {
        var event = DragEvent(action: 3, x: 1, y: 2)
        event.offsetX = 3; event.offsetY = 4; event.flags = 5; event.dragResult = true
        let description = ClipDescription(label: "label", mimeTypes: ["text/plain"])
        event.clipDescription = description
        event.dragSurface = SurfaceControl(name: "drag", layer: nil)
        event.permissions = Self.token
        try Self.check(event, on: AndroidRelease.allCases, whole: .android16) { p, release in
            p.append(Int32(3)); Self.floats(1, 2, to: &p)
            if release >= .android12 { Self.floats(3, 4, to: &p) }
            if release >= .android15 { p.append(Int32(5)) }
            Self.ints(1, 0, 1, to: &p)
            try description.write(to: &p)
            if release >= .android12 {
                p.append(Int32(1))
                try SurfaceControl(name: "drag", layer: nil).write(to: &p)
            }
            p.append(Int32(1)); p.appendStrongBinder(Self.token)
        }
        try Self.check(DragEvent(action: 4), on: [.android11], whole: .android11) { p, _ in
            Self.ints(4, 0, 0, 0, 0, 0, 0, to: &p)
        }
    }

    @Test func imeOnBackInvokedDispatcher() throws {
        let dispatcher = ImeOnBackInvokedDispatcher(resultReceiver: ResultReceiver(binder: Self.token))
        try Self.check(dispatcher, on: Self.releases(from: .android13), whole: .android13) { p, _ in
            p.append(Int32(1)); p.appendStrongBinder(Self.token)
        }
        try Self.check(ImeOnBackInvokedDispatcher(resultReceiver: nil), on: [.android16], whole: .android16) { p, _ in
            p.append(Int32(0))
        }
    }

    // MARK: - SoftApInfo

    @Test func softApInfo() throws {
        let bssid = try #require(MacAddress("02:00:00:00:00:01")), mld = try #require(MacAddress("02:00:00:00:00:02"))
        var info = SoftApInfo(frequency: 5180, bandwidth: 4)
        info.bssid = bssid; info.wifiStandard = 6; info.apInstanceIdentifier = "wlan1"
        info.idleShutdownTimeoutMillis = 600_000; info.mldAddress = mld
        try Self.check(info, on: AndroidRelease.allCases, whole: .android16) { p, release in
            Self.ints(5180, 4, to: &p)
            guard release >= .android12 else { return }
            p.append("android.net.MacAddress"); try bssid.write(to: &p)
            p.append(Int32(6)); p.append("wlan1"); p.append(Int64(600_000))
            if release >= .android15 { p.append(Int32(0)) }
            if release >= .android16 { p.append("android.net.MacAddress"); try mld.write(to: &p) }
        }
    }

    // MARK: - Input methods

    @Test func inlineSuggestionsRequest() throws {
        let style = Bundle(["k": .int(1)])
        let spec = InlinePresentationSpec(minimumWidth: 1, minimumHeight: 2, maximumWidth: 3, maximumHeight: 4, style: style)
        var request = InlineSuggestionsRequest(
            maxSuggestionCount: 5, presentationSpecs: [spec], hostPackageName: "host", supportedLocales: LocaleList("en-US")
        )
        func expected(_ p: inout Parcel, bits: Int32) throws {
            Self.ints(bits, 5, 1, to: &p)
            p.append("android.widget.inline.InlinePresentationSpec")
            Self.ints(1, 2, 3, 4, to: &p); try style.write(to: &p)
            p.append("host"); p.append(Int32(1)); p.appendString8("en-US")
            try Bundle().write(to: &p)
        }
        try Self.check(request, on: AndroidRelease.allCases, whole: .android11) { p, _ in
            try expected(&p, bits: 0); p.appendStrongBinder(nil); p.append(Int32(-1))
        }
        request.hostInputToken = Self.token; request.hostDisplayId = 6; request.tooltipPresentationSpec = spec
        try Self.check(request, on: AndroidRelease.allCases, whole: .android16) { p, release in
            try expected(&p, bits: release >= .android12 ? 0xA0 : 0x20)
            p.appendStrongBinder(Self.token); p.append(Int32(6))
            if release >= .android12 { Self.ints(1, 1, 2, 3, 4, to: &p); try style.write(to: &p) }
        }
    }

    @Test func handwritingGestures() throws {
        let area = RectF(left: 1, top: 2, right: 3, bottom: 4), end = RectF(left: 5, top: 6, right: 7, bottom: 8)
        let point = PointF(x: 9, y: 10), second = PointF(x: 11, y: 12)
        func appendArea(_ first: Float, to p: inout Parcel) {
            p.append(Int32(1)); Self.floats(first, first + 1, first + 2, first + 3, to: &p)
        }
        func appendPoint(_ first: Float, to p: inout Parcel) {
            p.append(Int32(1)); Self.floats(first, first + 1, to: &p)
        }
        let gestures: [(ParcelableHandwritingGesture, (inout Parcel) -> Void)] = [
            (.select(area, granularity: 1, fallback: "f"), {
                p in p.append(Int32(0x01)); p.appendString8("f"); p.append(Int32(1)); appendArea(1, to: &p)
            }),
            (.insert("new", at: point, fallback: nil), {
                p in p.append(Int32(0x02)); p.appendString8(nil); p.appendString8("new"); appendPoint(9, to: &p)
            }),
            (.delete(area, granularity: 2, fallback: "f"), {
                p in p.append(Int32(0x04)); p.appendString8("f"); p.append(Int32(2)); appendArea(1, to: &p)
            }),
            (.removeSpace(from: point, to: second, fallback: "f"), {
                p in p.append(Int32(0x08)); appendPoint(9, to: &p); appendPoint(11, to: &p); p.appendString8("f")
            }),
            (.joinOrSplit(at: point, fallback: "f"), {
                p in p.append(Int32(0x10)); appendPoint(9, to: &p); p.appendString8("f")
            }),
            (.selectRange(from: area, to: end, granularity: 1, fallback: "f"), {
                p in p.append(Int32(0x20)); p.appendString8("f"); p.append(Int32(1)); appendArea(1, to: &p); appendArea(5, to: &p)
            }),
            (.deleteRange(from: area, to: end, granularity: 1, fallback: "f"), {
                p in p.append(Int32(0x40)); p.appendString8("f"); p.append(Int32(1)); appendArea(1, to: &p); appendArea(5, to: &p)
            }),
            (.insertMode(at: point, cancellationToken: Self.token, fallback: "f"), {
                p in p.append(Int32(0x80)); p.appendString8("f"); appendPoint(9, to: &p); p.appendStrongBinder(Self.token)
            }),
        ]
        for (gesture, append) in gestures {
            try Self.check(gesture, on: Self.releases(from: .android14), whole: .android14) { p, _ in append(&p) }
        }
        #expect(Set(gestures.map(\.0.type)).count == gestures.count)
        #expect(gestures[0].0 != gestures[2].0)
        var unknown = Parcel()
        unknown.append(Int32(0x100))
        var reader = unknown.reader()
        #expect(throws: ParcelError.self) { try ParcelableHandwritingGesture(from: &reader) }
    }

    // MARK: - Translation

    /// What OpenJDK's `ObjectOutputStream` writes for a class with
    /// `ULocale`'s name, `serialVersionUID` and fields, holding `en_US`.
    private static let serializedLocale: [UInt8] = [
        0xAC, 0xED, 0x00, 0x05, 0x73, 0x72, 0x00, 0x18, 0x61, 0x6E, 0x64, 0x72, 0x6F, 0x69, 0x64, 0x2E, 0x69, 0x63,
        0x75, 0x2E, 0x75, 0x74, 0x69, 0x6C, 0x2E, 0x55, 0x4C, 0x6F, 0x63, 0x61, 0x6C, 0x65, 0x33, 0x8E, 0xF6, 0x68,
        0x46, 0xD0, 0x0B, 0xE1, 0x02, 0x00, 0x01, 0x4C, 0x00, 0x08, 0x6C, 0x6F, 0x63, 0x61, 0x6C, 0x65, 0x49, 0x44,
        0x74, 0x00, 0x12, 0x4C, 0x6A, 0x61, 0x76, 0x61, 0x2F, 0x6C, 0x61, 0x6E, 0x67, 0x2F, 0x53, 0x74, 0x72, 0x69,
        0x6E, 0x67, 0x3B, 0x78, 0x70, 0x74, 0x00, 0x05, 0x65, 0x6E, 0x5F, 0x55, 0x53,
    ]

    @Test func serializedULocale() throws {
        #expect(try SerializedULocale.bytes(localeId: "en_US") == Self.serializedLocale)
        #expect(try SerializedULocale.localeId(in: Self.serializedLocale) == "en_US")
        #expect(throws: SerializedULocale.FormatError.self) { try SerializedULocale.bytes(localeId: "é") }
        #expect(throws: SerializedULocale.FormatError.self) { try SerializedULocale.localeId(in: []) }
        #expect(throws: SerializedULocale.FormatError.self) {
            try SerializedULocale.localeId(in: Self.serializedLocale.dropLast())
        }
        var other = Self.serializedLocale
        other[40] = 0x03
        #expect(throws: SerializedULocale.FormatError.self) { try SerializedULocale.localeId(in: other) }
    }

    @Test func translationContext() throws {
        let source = TranslationSpec(localeId: "en_US"), target = TranslationSpec(localeId: "fr")
        #expect(source.language == "en")
        var context = TranslationContext(sourceSpec: source, targetSpec: target, translationFlags: 1)
        context.activityId = ActivityId(taskId: 7, activityToken: Self.token)
        try Self.check(context, on: Self.releases(from: .android12), whole: .android16) { p, release in
            if release >= .android13 { p.append(Int32(8)) }
            p.append(Int32(1)); p.append("en"); p.append("android.icu.util.ULocale")
            p.append(bytes: Self.serializedLocale); p.append(Int32(1))
            p.append(Int32(1)); p.append("fr"); p.append("android.icu.util.ULocale")
            p.append(bytes: Array(Self.serializedLocale.dropLast(7)) + [0, 2] + Array("fr".utf8)); p.append(Int32(1))
            p.append(Int32(1))
            if release >= .android13 { Self.ints(1, 7, to: &p); p.appendStrongBinder(Self.token) }
        }
        context.activityId = nil
        try Self.check(context, on: [.android13], whole: .android13) { p, _ in
            p.append(Int32(0)); p.append(Int32(1)); try source.write(to: &p); p.append(Int32(1)); try target.write(to: &p)
            Self.ints(1, 0, to: &p)
        }
    }

    // MARK: - SessionParams

    @Test func sessionParams() throws {
        var params = PackageInstaller.SessionParams(mode: 1)
        params.installScenario = 2; params.sizeBytes = 3; params.appPackageName = "app"; params.appLabel = "Label"
        params.originatingUri = "https://a"; params.originatingUid = 4; params.abiOverride = "abi"
        params.permissionStates = ["granted": 1, "denied": 2]; params.allowedRestrictedPermissions = ["restricted"]
        params.installerPackageName = "installer"; params.isStaged = true
        params.dataLoaderParams = DataLoaderParams(type: 2, packageName: "p", className: "c", arguments: "a")
        params.rollbackLifetimeMillis = 5; params.rollbackImpactLevel = 1; params.requireUserAction = 2
        params.packageSource = 3; params.isApplicationEnabledSettingPersistent = true
        params.developmentInstallFlags = 6; params.unarchiveId = 7; params.dexoptCompilerFilter = "speed"
        params.isAutoInstallDependenciesEnabled = false
        try Self.check(params, on: AndroidRelease.allCases, whole: .android16) { p, release in
            Self.ints(1, 0x40_0000, 1, 0, to: &p)
            if release >= .android12 { p.append(Int32(2)) }
            p.append(Int64(3)); p.append("app"); p.appendNullString(); p.append("Label")
            p.append("android.net.Uri$StringUri"); p.append(Int32(1)); p.appendString8("https://a")
            p.append(Int32(4)); p.appendNullString(); p.append("abi"); p.appendNullString()
            if release >= .android14 {
                // `VAL_STRING` and `VAL_INTEGER`.
                Self.ints(2, 0, to: &p); p.append("denied"); Self.ints(1, 2, 0, to: &p); p.append("granted")
                Self.ints(1, 1, to: &p)
            } else {
                p.append(Int32(1)); p.append("granted")
            }
            p.append(Int32(1)); p.append("restricted"); p.append(Int32(3)); p.append("installer")
            Self.ints(0, 1, 0, to: &p); p.append(Int64(-1))
            p.append("android.content.pm.DataLoaderParamsParcel")
            // The size and type, and 8 bytes for each one-letter string.
            Self.ints(32, 2, to: &p); p.append("p"); p.append("c"); p.append("a")
            p.append(Int32(0))
            if release >= .android15 { p.append(Int64(5)); p.append(Int32(1)) }
            if release >= .android12 { p.append(Int32(2)) }
            if release >= .android13 { p.append(Int32(3)) }
            if release >= .android14 { p.append(Int32(1)) }
            if release >= .android15 { Self.ints(6, 7, to: &p); p.append("speed") }
            if release >= .android16 { p.append(Int32(0)) }
        }
    }

    /// Before Android 14 a null array, which grants every permission, is not
    /// an empty one.
    @Test func sessionParamsPermissions() throws {
        for states in [nil, [:]] as [[String: Int32]?] {
            var params = PackageInstaller.SessionParams(mode: 1)
            params.permissionStates = states
            for (release, expected) in [(AndroidRelease.android13, states), (.android14, [:])] {
                try AndroidRelease.$scoped.withValue(release) { () throws in
                    var parcel = Parcel()
                    try params.write(to: &parcel)
                    var reader = parcel.reader()
                    #expect(try PackageInstaller.SessionParams(from: &reader).permissionStates == expected)
                }
            }
        }
    }

    /// Fields that are missing take defaults, and ones added later are skipped.
    @Test func dataLoaderParamsOfOtherSizes() throws {
        var short = Parcel()
        Self.ints(8, 1, 99, to: &short)
        var reader = short.reader()
        #expect(try DataLoaderParams(from: &reader) == DataLoaderParams(type: 1, packageName: ""))
        #expect(try reader.readInt32() == 99)
        var long = Parcel()
        Self.ints(36, 1, to: &long)
        for string in ["p", "c", "a"] { long.append(string) }
        Self.ints(42, 99, to: &long)
        reader = long.reader()
        #expect(try DataLoaderParams(from: &reader) == DataLoaderParams(type: 1, packageName: "p", className: "c", arguments: "a"))
        #expect(try reader.readInt32() == 99)
    }

    // MARK: - Smartspace

    @Test func smartspaceTargetEvent() throws {
        var action = SmartspaceAction(id: "action", title: "Title")
        action.subtitle = "Subtitle"; action.intent = Intent(action: "view"); action.userHandle = UserHandle(identifier: 0)
        action.extras = Bundle(["k": .int(1)])
        var target = SmartspaceTarget(
            id: "target", componentName: ComponentName(packageName: "p", className: "c"), userHandle: UserHandle(identifier: 0), featureType: 1
        )
        target.headerAction = action; target.creationTimeMillis = 2; target.expiryTimeMillis = 3; target.score = 0.5
        target.actionChips = [action]; target.isSensitive = true; target.sourceNotificationKey = "key"
        target.associatedTargetId = "other"; target.sliceUri = "content://slice"
        target.templateData = SmartspaceTemplateData(.init(templateType: 1))
        func appendAction(_ p: inout Parcel) throws {
            p.append("action"); p.append(Int32(0)); Self.text("Title", to: &p); Self.text("Subtitle", to: &p)
            Self.text(nil, to: &p); Self.ints(0, 1, to: &p); try Intent(action: "view").write(to: &p)
            Self.ints(1, 0, to: &p); try Bundle(["k": .int(1)]).write(to: &p)
        }
        let event = SmartspaceTargetEvent(target: target, actionId: "action", eventType: 4)
        try Self.check(event, on: Self.releases(from: .android12), whole: .android16) { p, release in
            p.append("android.app.smartspace.SmartspaceTarget"); p.append("target")
            p.append(Int32(1)); try appendAction(&p); p.append(Int32(0))
            p.append(Int64(2)); p.append(Int64(3)); p.appendFloat(0.5)
            Self.ints(1, 1, to: &p); try appendAction(&p)
            Self.ints(0, 1, 1, 0, to: &p); p.append("key")
            p.append(Int32(1)); p.append("p"); p.append("c"); Self.ints(1, 0, to: &p); p.append("other")
            Self.ints(1, 1, to: &p); p.appendString8("content://slice"); p.append(Int32(0))
            if release >= .android13 {
                p.append("android.app.smartspace.uitemplatedata.BaseTemplateData")
                Self.ints(1, 0, 0, 0, 0, 0, 0, to: &p)
            }
            if release >= .android15 { p.append(Int32(0)) }
            p.append("action"); p.append(Int32(4))
        }
        try Self.check(SmartspaceTargetEvent(eventType: 6), on: [.android12], whole: .android12) { p, _ in
            p.appendNullString(); p.appendNullString(); p.append(Int32(6))
        }
    }

    private typealias Template = SmartspaceTemplateData

    @Test func smartspaceTemplates() throws {
        let icon = Icon(.resource(packageName: "p", id: 5))
        let text = Template.Text("T", truncation: .middle, maxLines: 2)
        let image = Template.Image(icon, contentDescription: "D")
        var action = Template.TapAction(id: "A")
        action.shouldShowOnLockscreen = true
        func appendText(_ p: inout Parcel) { Self.text("T", to: &p); p.append("MIDDLE"); p.append(Int32(2)) }
        func appendImage(_ p: inout Parcel) throws {
            p.append(Int32(1)); try icon.write(to: &p); Self.text("D", to: &p); p.append(Int32(1))
        }
        func appendAction(_ p: inout Parcel) { Self.text("A", to: &p); Self.ints(0, 0, 0, -1, 1, to: &p) }
        func one(_ p: inout Parcel, _ append: (inout Parcel) throws -> Void) rethrows { p.append(Int32(1)); try append(&p) }
        func many(_ p: inout Parcel, _ append: (inout Parcel) throws -> Void) rethrows { Self.ints(1, 1, to: &p); try append(&p) }

        var common = Template.Common(
            templateType: 3,
            primaryItem: .init(
                text: text, icon: image, tapAction: action, loggingInfo: .init(instanceId: 6, featureType: 7, packageName: "P")
            )
        )
        common.layoutWeight = 8
        func appendCommon(_ p: inout Parcel) throws {
            Self.ints(3, 1, to: &p); one(&p, appendText); try one(&p, appendImage); one(&p, appendAction)
            Self.ints(1, 6, 7, to: &p); Self.text("P", to: &p)
            Self.ints(0, 0, 0, 0, 8, to: &p)
        }
        let templates: [(Template.Content, String, (inout Parcel) throws -> Void)] = [
            (.basic, "BaseTemplateData", { _ in }),
            (.carousel([.init(upperText: text, image: image, lowerText: nil, tapAction: action)], action: action), "CarouselTemplateData", {
                p in Self.ints(1, 1, to: &p); one(&p, appendText); try one(&p, appendImage); p.append(Int32(0))
                one(&p, appendAction); one(&p, appendAction)
            }),
            (.combinedCards([common]), "CombinedCardsTemplateData", { p in try many(&p, appendCommon) }),
            (.headToHead(title: text, first: .init(icon: image), second: .init(text: text), action: nil), "HeadToHeadTemplateData", {
                p in one(&p, appendText); try one(&p, appendImage); Self.ints(0, 0, to: &p); one(&p, appendText); p.append(Int32(0))
            }),
            (.subCard(icon: image, text: text, action: action), "SubCardTemplateData", {
                p in try one(&p, appendImage); one(&p, appendText); one(&p, appendAction)
            }),
            (.subImage(texts: [text], images: [image], action: action), "SubImageTemplateData", {
                p in many(&p, appendText); try many(&p, appendImage); one(&p, appendAction)
            }),
            (.subList(icon: image, texts: [text], action: action), "SubListTemplateData", {
                p in try one(&p, appendImage); many(&p, appendText); one(&p, appendAction)
            }),
        ]
        try AndroidRelease.$scoped.withValue(.android16) { () throws in
            for (content, name, append) in templates {
                let data = Template(common, content: content)
                var expected = Parcel(), parcel = Parcel()
                expected.append("android.app.smartspace.uitemplatedata." + name)
                try appendCommon(&expected); try append(&expected)
                try Template.write(data, to: &parcel)
                #expect(parcel == expected, "\(name)")
                var reader = expected.reader()
                #expect(try Template.readParcelable(from: &reader) == data, "\(name)")
                #expect(reader.isAtEnd, "\(name)")
            }
            var other = Parcel()
            other.append("com.example.TemplateData")
            var reader = other.reader()
            #expect(throws: ParcelableClassError.self) { try Template.readParcelable(from: &reader) }
        }
    }
}
