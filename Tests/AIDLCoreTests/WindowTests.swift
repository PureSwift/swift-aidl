import Binder
import Testing
@testable import AndroidFramework

/// Window, surface and insets parcelables against their Java and native
/// `writeToParcel` layouts.
@Suite struct WindowTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on releases: [AndroidRelease] = AndroidRelease.allCases,
        sourceLocation: SourceLocation = #_sourceLocation,
        expected: (inout Parcel, AndroidRelease) throws -> Void
    ) throws {
        for release in releases {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expectedParcel = Parcel()
                try expected(&expectedParcel, release)
                var parcel = Parcel()
                try value.write(to: &parcel)
                #expect(parcel == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                var reader = parcel.reader()
                let read = try T(from: &reader)
                #expect(reader.isAtEnd, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                // What the release does not have is lost, so compare what is written.
                var again = Parcel()
                try read.write(to: &again)
                #expect(again == expectedParcel, "\(T.self) on \(release)", sourceLocation: sourceLocation)
                if release == .android16 { #expect(read == value, sourceLocation: sourceLocation) }
            }
        }
    }

    private static func ints(_ values: Int32..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func floats(_ values: Float..., to parcel: inout Parcel) {
        for value in values { parcel.appendFloat(value) }
    }

    /// Reading `parcel` as `type` throws.
    private static func rejects<T: BinderParcelable>(
        _ type: T.Type, on release: AndroidRelease = .android16, _ fill: (inout Parcel) throws -> Void,
        sourceLocation: SourceLocation = #_sourceLocation
    ) rethrows {
        var parcel = Parcel()
        try fill(&parcel)
        AndroidRelease.$scoped.withValue(release) {
            var reader = parcel.reader()
            #expect(throws: (any Error).self, sourceLocation: sourceLocation) { try T(from: &reader) }
        }
    }

    // MARK: - Surfaces

    private static let producer = BinderStub(descriptor: "android.gui.IGraphicBufferProducer")
    private static let client = BinderStub(descriptor: "android.gui.ISurfaceComposerClient")
    private static let handle = BinderStub(descriptor: "handle")

    @Test func surface() throws {
        let surface = Surface(
            name: "preview", producer: Self.producer, isSingleBuffered: true, surfaceControlHandle: Self.handle)
        try Self.check(surface) { p, release in
            p.append("preview")
            Self.ints(1, 0x6271_7565, to: &p)  // 'bque'
            p.appendStrongBinder(Self.producer)
            if release >= .android12 { p.appendStrongBinder(Self.handle) }
        }
    }

    @Test func releasedSurface() throws {
        try Self.check(Surface(producer: nil)) { p, release in
            p.appendNullString()
            Self.ints(0, 0x6271_7565, to: &p)
            p.appendStrongBinder(nil)
            if release >= .android12 { p.appendStrongBinder(nil) }
        }
    }

    @Test func surfaceOfAnotherKindOfProducer() {
        Self.rejects(Surface.self) { p in
            p.append("preview")
            Self.ints(0, 0x6268_7562, to: &p)  // 'bhub'
            p.appendStrongBinder(nil)
            p.appendStrongBinder(nil)
        }
    }

    private static var surfaceControl: SurfaceControl {
        var layer = SurfaceControl.Layer(client: client, handle: handle)
        layer.layerId = 7
        layer.name = "leash#7"
        layer.transformHint = 4
        layer.width = 30
        layer.height = 40
        layer.format = 1
        return SurfaceControl(name: "leash", width: 10, height: 20, layer: layer)
    }

    private static func appendSurfaceControl(to p: inout Parcel, _ release: AndroidRelease) {
        p.append(Int32(5)); p.appendRaw(Array("leash".utf8) + [0, 0, 0])  // String8
        ints(10, 20, 1, to: &p)
        p.appendStrongBinder(client)
        p.appendStrongBinder(handle)
        if release == .android11 {
            p.appendStrongBinder(nil)  // the buffer producer
            p.append(Int32(4))
            return
        }
        p.append(Int32(7))
        if release >= .android14 { p.append("leash#7") }
        ints(4, 30, 40, 1, to: &p)
    }

    @Test func surfaceControl() throws {
        try Self.check(Self.surfaceControl) { Self.appendSurfaceControl(to: &$0, $1) }
    }

    @Test func surfaceControlWithProducer() throws {
        var control = Self.surfaceControl
        control.layer?.producer = Self.producer
        try Self.check(control, on: [.android11]) { p, _ in
            p.append(Int32(5)); p.appendRaw(Array("leash".utf8) + [0, 0, 0])
            Self.ints(10, 20, 1, to: &p)
            p.appendStrongBinder(Self.client)
            p.appendStrongBinder(Self.handle)
            p.appendStrongBinder(Self.producer)
            p.append(Int32(4))
        }
    }

    @Test func releasedSurfaceControl() throws {
        try Self.check(SurfaceControl(layer: nil)) { p, _ in Self.ints(-1, 0, 0, 0, to: &p) }
    }

    @Test func surfaceControlWithoutHandle() {
        for release in AndroidRelease.allCases {
            AndroidRelease.$scoped.withValue(release) {
                Self.rejects(SurfaceControl.self, on: release) { p in
                    Self.ints(-1, 0, 0, 1, to: &p)
                    p.appendStrongBinder(Self.client)
                    p.appendStrongBinder(nil)
                    for _ in 0 ..< 16 { p.append(Int32(0)) }
                }
            }
        }
    }

    @Test func surfacePackage() throws {
        let connection = BinderStub(descriptor: "android.view.accessibility.IAccessibilityEmbeddedConnection")
        let token = BinderStub(descriptor: "token")
        let host = BinderStub(descriptor: "android.view.ISurfaceControlViewHost")
        let package = SurfaceControlViewHost.SurfacePackage(
            surfaceControl: Self.surfaceControl, accessibilityEmbeddedConnection: connection,
            inputToken: token, remoteInterface: host)
        try Self.check(package) { p, release in
            Self.appendSurfaceControl(to: &p, release)
            p.appendStrongBinder(connection)
            if release >= .android12 { p.appendStrongBinder(token) }
            if release >= .android13 { p.appendStrongBinder(host) }
        }
    }

    @Test func inputTransferToken() throws {
        let token = BinderStub(descriptor: "token")
        try Self.check(InputTransferToken(token: token), on: [.android15, .android16]) { p, _ in
            p.appendStrongBinder(token)
        }
        Self.rejects(InputTransferToken.self) { $0.appendStrongBinder(nil) }
    }

    // MARK: - Display areas

    @Test func displayAreaInfo() throws {
        let container = BinderStub(descriptor: "android.window.IWindowContainerToken")
        var info = DisplayAreaInfo(token: WindowContainerToken(binder: container), displayId: 2, featureId: 3)
        info.configuration.densityDpi = 420
        info.rootDisplayAreaId = 4
        try Self.check(info) { p, release in
            p.appendStrongBinder(container)
            try info.configuration.write(to: &p)
            Self.ints(2, 3, to: &p)
            if release >= .android12L { p.append(Int32(4)) }
        }
    }

    // MARK: - Insets

    private static func rect(_ first: Int32) -> Rect {
        Rect(left: first, top: first + 1, right: first + 2, bottom: first + 3)
    }

    private static func appendRect(_ first: Int32, to p: inout Parcel) {
        ints(first, first + 1, first + 2, first + 3, to: &p)
    }

    private static var source: InsetsSource {
        var source = InsetsSource(id: 9, type: 1, frame: rect(10), isVisible: true)
        source.visibleFrame = rect(20)
        source.flags = 2
        source.sideHint = 4
        source.boundingRects = [rect(30)]
        return source
    }

    private static func appendSource(to p: inout Parcel, _ release: AndroidRelease) {
        if release >= .android14 { p.append(Int32(9)) }
        p.append(Int32(1))
        if release == .android11 { p.append(Int32(1)) }
        appendRect(10, to: &p)
        p.append(Int32(1)); appendRect(20, to: &p)
        p.append(Int32(1))  // visible
        if release >= .android14 { p.append(Int32(2)) }
        if release == .android13 || release == .android14 { p.append(Int32(0)) }  // rounded corner frame
        guard release >= .android15 else { return }
        ints(4, 1, 1, to: &p); appendRect(30, to: &p)
    }

    @Test func insetsSource() throws {
        try Self.check(Self.source) { Self.appendSource(to: &$0, $1) }
        var rounded = Self.source
        rounded.insetsRoundedCornerFrame = true
        try Self.check(rounded, on: [.android13, .android14]) { p, release in
            if release >= .android14 { p.append(Int32(9)) }
            p.append(Int32(1)); Self.appendRect(10, to: &p)
            p.append(Int32(1)); Self.appendRect(20, to: &p)
            p.append(Int32(1))
            if release >= .android14 { p.append(Int32(2)) }
            p.append(Int32(1))
        }
    }

    @Test func insetsState() throws {
        var state = InsetsState(displayFrame: Self.rect(1), sources: [Self.source])
        state.displayCutout?.safeInsets = Rect(left: 0, top: 80, right: 0, bottom: 0)
        state.displayCutout?.left = Self.rect(40)
        state.displayCutout?.top = Self.rect(50)
        state.displayCutout?.right = Self.rect(60)
        state.displayCutout?.bottom = Self.rect(70)
        state.displayCutout?.waterfallInsets = Insets(left: 1, top: 2, right: 3, bottom: 4)
        state.displayCutout?.displayWidth = 1080
        state.displayCutout?.displayHeight = 2400
        state.displayCutout?.physicalDisplayWidth = 1440
        state.displayCutout?.physicalDisplayHeight = 3200
        state.displayCutout?.density = 2.5
        state.displayCutout?.specification = "M 0,0 Z"
        state.displayCutout?.rotation = 1
        state.displayCutout?.scale = 0.75
        state.displayCutout?.physicalPixelDisplaySizeRatio = 0.5
        state.displayCutout?.sideOverrides = [-1, 2, -1, 3]
        state.roundedCorners?.topRight = RoundedCorner(position: 1, radius: 8, center: Point(x: 9, y: 10))
        state.roundedCorners?.bottomLeft = nil
        state.roundedCornerFrame = Self.rect(100)
        state.privacyIndicatorBounds = PrivacyIndicatorBounds(staticBounds: [Self.rect(90), nil, nil, nil], rotation: 3)
        state.displayShape?.specification = "Z"
        state.displayShape?.displayWidth = 5
        state.displayShape?.displayHeight = 6
        state.displayShape?.physicalPixelDisplaySizeRatio = 1.5
        state.displayShape?.rotation = 2
        state.displayShape?.offsetX = 7
        state.displayShape?.offsetY = 8
        state.displayShape?.scale = 2
        state.sequence = 12

        func appendSources(to p: inout Parcel, _ release: AndroidRelease) {
            // Java's array has a place for each type, and this is type 1.
            Self.ints(release < .android13 ? 22 : 24, 0, 1, to: &p)
            Self.appendSource(to: &p, release)
            for _ in 2 ..< (release < .android13 ? 22 : 24) { p.append(Int32(0)) }
        }
        try Self.check(state) { p, release in
            if release == .android11 {
                p.append("android.graphics.Rect"); Self.appendRect(1, to: &p)
                p.append(Int32(16))
                p.appendNullString()
                p.append("android.view.InsetsSource"); Self.appendSource(to: &p, release)
                for _ in 2 ..< 16 { p.appendNullString() }
                return
            }
            Self.appendRect(1, to: &p)
            // The cutout.
            Self.ints(1, 1, 0, 80, 0, 0, 4, to: &p)
            for first in [40, 50, 60, 70] as [Int32] { p.append(Int32(1)); Self.appendRect(first, to: &p) }
            Self.ints(1, 1, 2, 3, 4, 1080, 2400, to: &p)
            if release >= .android13 { Self.ints(1440, 3200, to: &p) }
            p.appendFloat(2.5); p.append("M 0,0 Z"); p.append(Int32(1)); p.appendFloat(0.75)
            if release >= .android13 { p.appendFloat(0.5) }
            if release >= .android15 { Self.ints(4, -1, 2, -1, 3, to: &p) }
            if release < .android14 { appendSources(to: &p, release) }
            // The rounded corners, the last of them missing.
            Self.ints(1, 1, 4, 1, 0, 0, 0, 0, 1, 1, 8, 9, 10, 1, 2, 0, 0, 0, 0, to: &p)
            if release >= .android13 { Self.appendRect(100, to: &p) }
            // The privacy indicator.
            Self.ints(1, 4, 1, 90, 91, 92, 93, 0, 0, 0, 3, to: &p)
            guard release >= .android14 else { return }
            // The display shape.
            p.append(Int32(1)); p.append(Int32(1)); p.appendRaw([UInt8(ascii: "Z"), 0, 0, 0])
            Self.ints(5, 6, to: &p); p.appendFloat(1.5); Self.ints(2, 7, 8, to: &p); p.appendFloat(2)
            if release >= .android16 { p.append(Int32(12)) }
            Self.ints(1, 1, to: &p); Self.appendSource(to: &p, release)
        }
    }

    /// What Java's `InsetsState()` writes.
    @Test func defaultInsetsState() throws {
        try Self.check(InsetsState()) { p, release in
            if release == .android11 {
                p.append("android.graphics.Rect"); Self.ints(0, 0, 0, 0, 16, to: &p)
                for _ in 0 ..< 16 { p.appendNullString() }
                return
            }
            Self.ints(0, 0, 0, 0, 0, to: &p)  // the frame, and no cutout
            if release < .android14 {
                let count: Int32 = release < .android13 ? 22 : 24
                p.append(count)
                for _ in 0 ..< count { p.append(Int32(0)) }
            }
            Self.ints(1, 0, to: &p)  // square corners
            if release >= .android13 { Self.ints(0, 0, 0, 0, to: &p) }
            Self.ints(1, 4, 0, 0, 0, 0, 0, to: &p)
            guard release >= .android14 else { return }
            Self.ints(1, 0, 0, to: &p)  // an empty String8 has a terminator
            Self.ints(0, 0, 0, 0, 0, 0, to: &p); p.appendFloat(1)
            if release >= .android16 { p.append(Int32.min) }
            p.append(Int32(0))
        }
    }

    @Test func insetsStateWithNulls() throws {
        var state = InsetsState()
        state.displayCutout = nil
        state.roundedCorners = nil
        state.privacyIndicatorBounds = nil
        state.displayShape = nil
        try Self.check(state, on: [.android16]) { p, _ in
            Self.ints(0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, .min, 0, to: &p)
        }
    }

    /// Through Android 13, Java keeps sources in an array with one place for
    /// each type, and fails to read an array of another length.
    @Test func insetsSourcesWithoutAPlace() throws {
        for release in [AndroidRelease.android11, .android12, .android13] {
            AndroidRelease.$scoped.withValue(release) {
                var parcel = Parcel()
                #expect(throws: InsetsState.SourceTypeError(type: 256)) {
                    try InsetsState(sources: [InsetsSource(type: 256)]).write(to: &parcel)
                }
                #expect(throws: InsetsState.SourceTypeError(type: -1)) {
                    try InsetsState(sources: [InsetsSource(type: -1)]).write(to: &parcel)
                }
                #expect(throws: InsetsState.SourceTypeError(type: 3)) {
                    try InsetsState(sources: [InsetsSource(type: 3), InsetsSource(type: 3)]).write(to: &parcel)
                }
            }
        }
        Self.rejects(InsetsState.self, on: .android12) { p in
            Self.ints(0, 0, 0, 0, 0, 1, 0, 1, 0, 0, to: &p)  // one place, not 22
        }
    }

    @Test func insetsSourceControl() throws {
        let request = BinderStub(descriptor: "request")
        var control = InsetsSourceControl(id: 9, type: 8, leash: Self.surfaceControl, surfacePosition: Point(x: 5, y: 6))
        control.isInitiallyVisible = true
        control.insetsHint = Insets(left: 1, top: 2, right: 3, bottom: 4)
        control.skipsAnimationOnce = true
        control.imeStatsToken = ImeTracker.Token(binder: request, tag: "ime")
        func append(to p: inout Parcel, _ release: AndroidRelease) {
            if release == .android11 {
                p.append(Int32(8))
                p.append("android.view.SurfaceControl"); Self.appendSurfaceControl(to: &p, release)
                p.append("android.graphics.Point"); Self.ints(5, 6, to: &p)
                return
            }
            if release >= .android14 { p.append(Int32(9)) }
            Self.ints(8, 1, to: &p); Self.appendSurfaceControl(to: &p, release)
            if release >= .android14 { p.append(Int32(1)) }
            Self.ints(1, 5, 6, 1, 1, 2, 3, 4, 1, to: &p)
            guard release >= .android16 else { return }
            p.append(Int32(1)); p.appendStrongBinder(request); p.append(Int32(3)); p.appendRaw(Array("ime".utf8) + [0])
        }
        try Self.check(control) { append(to: &$0, $1) }

        var controls = InsetsSourceControl.Array([control])
        controls.sequence = 11
        try Self.check(controls, on: [.android14, .android15, .android16]) { p, release in
            Self.ints(1, 1, to: &p); append(to: &p, release)
            if release >= .android16 { p.append(Int32(11)) }
        }
    }

    // MARK: - Window parameters

    private static let activity = BinderStub(descriptor: "activity")
    private static let context = BinderStub(descriptor: "context")

    /// Each field set to a value of its own.
    private static var params: WindowManager.LayoutParams {
        var params = WindowManager.LayoutParams()
        params.width = 1; params.height = 2; params.x = 3; params.y = 4; params.type = 5; params.flags = 6
        params.privateFlags = 7; params.softInputMode = 8; params.layoutInDisplayCutoutMode = 9; params.gravity = 10
        params.horizontalMargin = 11; params.verticalMargin = 12; params.format = 13; params.windowAnimations = 14
        params.alpha = 15; params.dimAmount = 16; params.screenBrightness = 17; params.buttonBrightness = 18
        params.rotationAnimation = 19
        params.token = BinderToken(activity); params.windowContextToken = BinderToken(context)
        params.packageName = "com.example"; params.title = "Title"
        params.screenOrientation = 20; params.preferredRefreshRate = 21; params.preferredDisplayModeId = 22
        params.preferredMinDisplayRefreshRate = 23; params.preferredMaxDisplayRefreshRate = 24
        params.systemUiVisibility = 25; params.subtreeSystemUiVisibility = 26; params.hasSystemUiListeners = true
        params.inputFeatures = 27; params.userActivityTimeout = 28; params.surfaceInsets = rect(30)
        params.hasManualSurfaceInsets = true; params.receivesInsetsIgnoringZOrder = true
        params.preservesPreviousSurfaceInsets = false; params.accessibilityIdOfAnchor = 34
        params.accessibilityTitle = "Anchor"; params.colorMode = 35; params.hideTimeoutMilliseconds = 36
        params.insetsAppearance = 37; params.insetsBehavior = 38; params.fitInsetsTypes = 39; params.fitInsetsSides = 40
        params.fitsInsetsIgnoringVisibility = true; params.prefersMinimalPostProcessing = false
        params.blurBehindRadius = 41
        return params
    }

    private static func appendText(_ text: String, to p: inout Parcel) {
        p.append(Int32(1))  // plain text
        p.appendString8(text)
    }

    /// The fields every release ends its common part with.
    private static func appendParams(to p: inout Parcel, _ release: AndroidRelease) {
        let has12 = release >= .android12
        ints(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, to: &p); floats(11, 12, to: &p)
        ints(13, 14, to: &p); floats(15, 16, 17, 18, to: &p); ints(19, to: &p)
        p.appendStrongBinder(activity)
        if has12 { p.appendStrongBinder(context) }
        p.append("com.example"); appendText("Title", to: &p)
        ints(20, to: &p); floats(21, to: &p); ints(22, to: &p)
        if has12 { floats(23, 24, to: &p) }
        ints(25, 26, 1, 27, to: &p); p.append(Int64(28))
        ints(30, 31, 32, 33, 1, to: &p)
        if has12 { ints(1, to: &p) }
        ints(0, to: &p); p.append(Int64(34))
        appendText("Anchor", to: &p)
        ints(35, to: &p); p.append(Int64(36))
        ints(37, 38, 39, 40, 1, 0, to: &p)
        if has12 { ints(41, to: &p) }
    }

    @Test func layoutParams() throws {
        var params = Self.params
        params.wallpaperTouchEventsEnabled = false
        params.providedInsets = [InsetsFrameProvider(id: 50)]
        params.forciblyShownTypes = 51
        params.displayFlags = 52
        params.desiredHdrHeadroom = 53
        params.frameRateBoostOnTouch = false
        params.paramsForRotation = [nil, Self.params]
        try Self.check(params) { p, release in
            Self.appendParams(to: &p, release)
            if release < .android12L { p.append(Int32(0)); return }
            if release == .android12L {
                // No types, two zero insets, then the count twice.
                Self.ints(0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 1, to: &p)
                Self.appendParams(to: &p, release)
                Self.ints(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, to: &p)
                return
            }
            if release == .android13 {
                // No types or sizes, no corner frame, then the count twice.
                Self.ints(0, 0, 0, 0, 2, 2, 0, 1, to: &p)
                Self.appendParams(to: &p, release)
                Self.ints(0, 0, 0, 0, 0, to: &p)
                return
            }
            if release == .android14 { p.append(Int32(0)) }  // corner frame
            Self.ints(0, 1, 1, to: &p)
            try InsetsFrameProvider(id: 50).write(to: &p)
            if release >= .android15 { p.append(Int32(51)) }
            Self.ints(2, 0, 1, to: &p)
            Self.appendParams(to: &p, release)
            if release == .android14 { p.append(Int32(0)) }
            Self.ints(1, -1, to: &p)  // wallpaper touches, no insets
            if release >= .android15 { p.append(Int32(0)) }
            Self.ints(-1, 0, to: &p)  // no rotations or display flags
            if release >= .android15 { Self.floats(0, to: &p); Self.ints(1, 1, to: &p) }
            p.append(Int32(52))
            if release >= .android15 { Self.floats(53, to: &p); Self.ints(0, 1, to: &p) }
        }
    }

    /// The types of insets a window gave, and their sizes, before Android 14.
    @Test func layoutParamsWithProvidedTypes() throws {
        var params = Self.params
        params.providesInsetsTypes = [1, 4]
        params.providedInternalInsets = [nil, Insets(left: 1, top: 2, right: 3, bottom: 4)]
        params.providedInternalImeInsets = [Insets(left: 5, top: 6, right: 7, bottom: 8)]
        params.insetsRoundedCornerFrame = true
        try Self.check(params, on: [.android11, .android12, .android12L, .android13]) { p, release in
            Self.appendParams(to: &p, release)
            Self.ints(2, 2, 1, 4, to: &p)
            if release == .android12L {
                // One of each for both types, which is the first, and no rotations.
                Self.ints(0, 0, 0, 0, 5, 6, 7, 8, 0, to: &p)
            }
            guard release >= .android13 else { return }
            Self.ints(2, 2, 0, 1, 1, 2, 3, 4, to: &p)
            Self.ints(1, 1, 1, 5, 6, 7, 8, to: &p)
            Self.ints(1, 0, to: &p)
        }
        // Java misreads empty arrays, so they are sent as none.
        var empty = Self.params
        empty.providesInsetsTypes = []
        empty.providedInternalInsets = []
        empty.paramsForRotation = []
        try Self.check(empty, on: [.android11, .android12, .android12L, .android13]) { p, release in
            Self.appendParams(to: &p, release)
            p.append(Int32(0))
            if release == .android12L { Self.ints(0, 0, 0, 0, 0, 0, 0, 0, 0, to: &p) }
            if release >= .android13 { Self.ints(0, 0, 0, 0, to: &p) }
        }
    }

    /// Android 12L has one size for all the types a window gives.
    @Test func layoutParamsWithOneProvidedSize() throws {
        try AndroidRelease.$scoped.withValue(.android12L) { () throws in
            var params = Self.params
            params.providesInsetsTypes = [1]
            params.providedInternalInsets = [Insets(left: 1, top: 2, right: 3, bottom: 4)]
            var parcel = Parcel(), expected = Parcel()
            try params.write(to: &parcel)
            Self.appendParams(to: &expected, .android12L)
            Self.ints(1, 1, 1, 1, 2, 3, 4, 0, 0, 0, 0, 0, to: &expected)
            #expect(parcel == expected)
            var reader = parcel.reader()
            #expect(try WindowManager.LayoutParams(from: &reader) == params)
            #expect(reader.isAtEnd)
        }
    }

    /// A count the parcel has no room for is not a reason to make room.
    @Test func layoutParamsWithAHugeCount() {
        Self.rejects(WindowManager.LayoutParams.self, on: .android13) { p in
            Self.appendParams(to: &p, .android13)
            Self.ints(0, .max, .max, to: &p)
        }
        Self.rejects(WindowManager.LayoutParams.self, on: .android13) { p in
            Self.appendParams(to: &p, .android13)
            Self.ints(.max, .max, to: &p)
        }
    }

    /// Java's defaults, whose system bars Android 14 added to.
    @Test func defaultLayoutParams() {
        for release in AndroidRelease.allCases {
            AndroidRelease.$scoped.withValue(release) {
                let params = WindowManager.LayoutParams()
                #expect(params.width == -1 && params.height == -1)
                #expect(params.type == 2 && params.format == -1)
                #expect(params.fitInsetsTypes == (release >= .android14 ? 1 | 2 | 4 | 512 : 1 | 2 | 4))
                #expect(params.accessibilityIdOfAnchor == Int64(Int32.max) << 32 | Int64(Int32.max))
            }
        }
    }
}
