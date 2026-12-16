@testable import AndroidFramework
import Binder
import Testing

/// `EditorInfo`, `TransitionInfo`, `SurfaceControl.Transaction`,
/// `VibrationEffect` and `CombinedVibration`, against field lists taken from
/// each release's `writeToParcel`.
@Suite struct EditorTransitionVibrationTests {

    private static let from12 = AndroidRelease.allCases.filter { $0 >= .android12 }

    /// Writes as `expected` on each release, and reads back to what writes the
    /// same, which drops what the release does not have.
    private static func check<T: BinderParcelable>(
        _ value: T, on releases: [AndroidRelease], sourceLocation: SourceLocation = #_sourceLocation,
        expected: (inout Parcel, AndroidRelease) throws -> Void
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
            }
        }
    }

    private static func ints(_ values: Int32..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func text(_ string: String?, to parcel: inout Parcel) {
        parcel.append(Int32(1))
        parcel.appendString8(string)
    }

    // MARK: - EditorInfo

    private static var editor: EditorInfo {
        var editor = EditorInfo()
        editor.inputType = 1; editor.imeOptions = 2; editor.privateImeOptions = "private"
        editor.internalImeOptions = 3; editor.actionLabel = "Go"; editor.actionId = 4
        editor.initialSelectionStart = 5; editor.initialSelectionEnd = 6; editor.initialCapsMode = 7
        editor.initialToolType = 8; editor.hintText = "Hint"; editor.label = "Label"
        editor.packageName = "com.example"; editor.autofillId = AutofillId(viewID: 9)
        editor.fieldId = 10; editor.fieldName = "field"; editor.extras = Bundle(["k": .int(1)])
        editor.supportedHandwritingGestureTypes = 11; editor.supportedHandwritingGesturePreviewTypes = 12
        editor.isStylusHandwritingEnabled = true
        editor.initialSurroundingText = SurroundingText("abc", selectionStart: 1, selectionEnd: 2, offset: 13)
        editor.hintLocales = LocaleList("en-US"); editor.contentMimeTypes = ["image/png"]
        editor.targetInputMethodUser = UserHandle(identifier: 14); editor.isWritingToolsEnabled = false
        return editor
    }

    @Test func editorInfo() throws {
        try Self.check(Self.editor, on: AndroidRelease.allCases) { p, release in
            Self.ints(1, 2, to: &p); p.append("private")
            if release >= .android12 { p.append(Int32(3)) }
            Self.text("Go", to: &p); Self.ints(4, 5, 6, 7, to: &p)
            if release >= .android14 { p.append(Int32(8)) }
            Self.text("Hint", to: &p); Self.text("Label", to: &p)
            p.append("com.example"); p.append("android.view.autofill.AutofillId"); Self.ints(9, 0, to: &p)
            p.append(Int32(10)); p.append("field")
            try p.appendBundle(Bundle(["k": .int(1)]))
            if release >= .android14 { Self.ints(11, 12, to: &p) }
            if release >= .android15 { p.append(Int32(1)) }
            if release >= .android12 { p.append(Int32(1)) }
            Self.text("abc", to: &p); Self.ints(1, 2, to: &p)
            if release >= .android12 { p.append(Int32(13)) }
            p.appendString8("en-US"); p.append(Int32(1)); p.append("image/png"); p.append(Int32(14))
            if release >= .android16 { p.append(Int32(0)) }
        }
        try AndroidRelease.$scoped.withValue(.android16) { () throws in
            var parcel = Parcel()
            try Self.editor.write(to: &parcel)
            var reader = parcel.reader()
            #expect(try EditorInfo(from: &reader) == Self.editor)
        }
    }

    /// Java's defaults.
    @Test func emptyEditorInfo() throws {
        try Self.check(EditorInfo(), on: AndroidRelease.allCases) { p, release in
            Self.ints(0, 0, -1, to: &p)
            if release >= .android12 { p.append(Int32(0)) }
            Self.text(nil, to: &p); Self.ints(0, -1, -1, 0, to: &p)
            if release >= .android14 { p.append(Int32(0)) }
            Self.text(nil, to: &p); Self.text(nil, to: &p)
            Self.ints(-1, -1, 0, -1, -1, to: &p)  // package, autofill ID, field ID and name, extras
            if release >= .android14 { Self.ints(0, 0, to: &p) }
            if release >= .android15 { p.append(Int32(0)) }
            if release >= .android12 { p.append(Int32(0)) } else { Self.text(nil, to: &p); Self.ints(0, 0, to: &p) }
            p.appendString8(""); Self.ints(-1, -10000, to: &p)
            if release >= .android16 { p.append(Int32(1)) }
        }
    }

    // MARK: - Vibrations

    private static func segment(
        _ name: String, to parcel: inout Parcel, _ release: AndroidRelease, _ fields: (inout Parcel) -> Void
    ) {
        var value = Parcel()
        value.append("android.os.vibrator." + name)
        fields(&value)
        parcel.append(Int32(4))
        if release >= .android13 { parcel.append(Int32(value.bytes.count)) }
        parcel.appendRaw(value.bytes)
    }

    private static let click = VibrationEffect.composed(segments: [.prebaked(effectId: 0)], repeatIndex: -1)

    private static func appendClick(to parcel: inout Parcel, _ release: AndroidRelease) {
        if release >= .android16 { parcel.append(Int32(1)) }
        parcel.append(Int32(1))
        segment("PrebakedSegment", to: &parcel, release) { ints(1, 0, 1, 1, to: &$0) }
        parcel.append(Int32(-1))
    }

    @Test func vibrationSegments() throws {
        let effect = VibrationEffect.composed(segments: [
            .step(amplitude: 0.5, frequency: 100, duration: 20),
            .ramp(startAmplitude: 0, endAmplitude: 1, startFrequency: 2, endFrequency: 3, duration: 4),
            .prebaked(effectId: 5, fallback: false, strength: 2),
            .primitive(id: 6, scale: 0.25, delay: 7, delayType: 1),
        ], repeatIndex: 1)
        try Self.check(effect, on: Self.from12) { p, release in
            if release >= .android16 { p.append(Int32(1)) }
            p.append(Int32(4))
            Self.segment("StepSegment", to: &p, release) {
                $0.append(Int32(3)); $0.appendFloat(0.5); $0.appendFloat(100); $0.append(Int32(20))
            }
            Self.segment("RampSegment", to: &p, release) {
                $0.append(Int32(4))
                for value: Float in [0, 1, 2, 3] { $0.appendFloat(value) }
                $0.append(Int32(4))
            }
            Self.segment("PrebakedSegment", to: &p, release) { Self.ints(1, 5, 0, 2, to: &$0) }
            Self.segment("PrimitiveSegment", to: &p, release) {
                Self.ints(2, 6, to: &$0); $0.appendFloat(0.25); $0.append(Int32(7))
                if release >= .android16 { $0.append(Int32(1)) }
            }
            p.append(Int32(1))
        }
    }

    @Test func envelopeSegmentsNeedAndroid16() throws {
        let effect = VibrationEffect.composed(segments: [
            .pwle(startAmplitude: 1, endAmplitude: 2, startFrequency: 3, endFrequency: 4, duration: 5),
            .basicPwle(startIntensity: 1, endIntensity: 2, startSharpness: 3, endSharpness: 4, duration: 6),
        ], repeatIndex: -1)
        try Self.check(effect, on: [.android16]) { p, release in
            Self.ints(1, 2, to: &p)
            for (name, duration) in [("PwleSegment", Int64(5)), ("BasicPwleSegment", 6)] {
                Self.segment(name, to: &p, release) {
                    $0.append(Int32(5))
                    for value: Float in [1, 2, 3, 4] { $0.appendFloat(value) }
                    $0.append(duration)
                }
            }
            p.append(Int32(-1))
        }
        AndroidRelease.$scoped.withValue(.android15) {
            var parcel = Parcel()
            #expect(throws: VibrationEffectError.segmentBeforeAndroid16) { try effect.write(to: &parcel) }
        }
    }

    /// A segment class this does not know is kept where it has a length.
    @Test func unknownSegments() throws {
        func fill(_ p: inout Parcel, _ release: AndroidRelease) {
            p.append(Int32(1))
            Self.segment("FutureSegment", to: &p, release) { Self.ints(9, 8, 7, to: &$0) }
            p.append(Int32(-1))
        }
        try AndroidRelease.$scoped.withValue(.android15) { () throws in
            var parcel = Parcel(), again = Parcel()
            fill(&parcel, .android15)
            var reader = parcel.reader()
            let effect = try VibrationEffect(from: &reader)
            #expect(reader.isAtEnd)
            try effect.write(to: &again)
            #expect(again == parcel)
        }
        AndroidRelease.$scoped.withValue(.android12) {
            var parcel = Parcel()
            fill(&parcel, .android12)
            var reader = parcel.reader()
            #expect(throws: ParcelableClassError.self) { try VibrationEffect(from: &reader) }
        }
    }

    @Test func vibrationsNeedAndroid12() {
        AndroidRelease.$scoped.withValue(.android11) {
            var parcel = Parcel()
            #expect(throws: VibrationEffectError.unsupportedBeforeAndroid12) { try Self.click.write(to: &parcel) }
            Self.ints(1, 0, to: &parcel)
            var reader = parcel.reader()
            #expect(throws: VibrationEffectError.unsupportedBeforeAndroid12) { try VibrationEffect(from: &reader) }
        }
    }

    @Test func combinedVibrations() throws {
        try Self.check(CombinedVibration.mono(Self.click), on: Self.from12) { p, release in
            p.append(Int32(1)); Self.appendClick(to: &p, release)
        }
        let stereo = CombinedVibration.stereo([7: Self.click, 3: Self.click])
        try Self.check(stereo, on: Self.from12) { p, release in
            Self.ints(2, 2, to: &p)
            for vibrator: Int32 in [3, 7] { p.append(vibrator); Self.appendClick(to: &p, release) }
        }
        let sequence = CombinedVibration.sequential([.init(.mono(Self.click)), .init(delay: 50, stereo)])
        try Self.check(sequence, on: Self.from12) { p, release in
            Self.ints(3, 2, 0, 1, to: &p); Self.appendClick(to: &p, release)
            Self.ints(50, 2, 2, to: &p)
            for vibrator: Int32 in [3, 7] { p.append(vibrator); Self.appendClick(to: &p, release) }
        }
    }

    /// Nothing in the format stops a sequence holding itself many times over.
    @Test func combinedVibrationNestingIsLimited() {
        var parcel = Parcel()
        for _ in 0 ..< 10_000 { Self.ints(3, 1, 0, to: &parcel) }
        var reader = parcel.reader()
        #expect(throws: ParcelNestingError.self) { try CombinedVibration(from: &reader) }
        parcel = Parcel()
        parcel.append(Int32(4))
        reader = parcel.reader()
        #expect(throws: ParcelError.self) { try CombinedVibration(from: &reader) }
    }

    // MARK: - TransitionInfo

    private static let container = WindowContainerToken(binder: BinderStub(descriptor: "container"))
    private static let parent = WindowContainerToken(binder: BinderStub(descriptor: "parent"))
    private static let fragment = BinderStub(descriptor: "fragment")

    private static func surface(_ name: String) -> SurfaceControl { SurfaceControl(name: name, layer: nil) }

    private static func appendSurface(_ name: String?, to p: inout Parcel) {
        p.appendString8(name); ints(0, 0, 0, to: &p)
    }

    private static var options: TransitionInfo.AnimationOptions {
        var options = TransitionInfo.AnimationOptions(type: 1)
        options.enterResourceId = 2; options.changeResourceId = 3; options.exitResourceId = 4
        options.backgroundColor = 5; options.overridesTaskTransition = true; options.packageName = "com.example"
        options.transitionBounds = Rect(left: 6, top: 7, right: 8, bottom: 9); options.animations = 10
        options.customOpenTransition = .init(enterResourceId: 11, exitResourceId: 12, backgroundColor: 13)
        options.userId = 14
        return options
    }

    private static func appendOptions(to p: inout Parcel, _ release: AndroidRelease) {
        ints(1, 1, 2, to: &p)
        if release >= .android15 { p.append(Int32(3)) }
        p.append(Int32(4))
        if release >= .android13, release != .android16 { p.append(Int32(5)) }
        p.append(Int32(1)); p.append("com.example"); ints(6, 7, 8, 9, 0, to: &p)
        if release >= .android13 { p.append(Int32(10)) }
        if release >= .android14 { ints(1, 11, 12, 13, 0, to: &p) }
        if release >= .android16 { p.append(Int32(14)) }
    }

    private static var change: TransitionInfo.Change {
        var change = TransitionInfo.Change(container: container, leash: surface("leash"))
        change.parent = parent; change.lastParent = container; change.mode = 1; change.flags = 2
        change.startBounds = Rect(left: 3, top: 4, right: 5, bottom: 6)
        change.endBounds = Rect(left: 7, top: 8, right: 9, bottom: 10)
        change.endRelativeOffset = Point(x: 11, y: 12); change.endParentSize = Point(x: 13, y: 14)
        change.allowsEnterPictureInPicture = true; change.startDisplayId = 15; change.endDisplayId = 16
        change.startRotation = 17; change.endRotation = 18; change.endFixedRotation = 19
        change.rotationAnimation = 20; change.backgroundColor = 21; change.snapshot = surface("snapshot")
        change.snapshotLuma = 0.5; change.activityComponent = ComponentName(packageName: "p", className: "c")
        change.animationOptions = options; change.taskFragmentToken = BinderToken(fragment)
        return change
    }

    private static func appendChange(to p: inout Parcel, _ release: AndroidRelease) {
        p.append(Int32(1)); p.appendStrongBinder(container.binder)
        p.append(Int32(1)); p.appendStrongBinder(parent.binder)
        if release >= .android14 { p.append(Int32(1)); p.appendStrongBinder(container.binder) }
        appendSurface("leash", to: &p)
        ints(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, to: &p)
        if release >= .android16 { ints(13, 14, to: &p) }
        p.append(Int32(0))  // task
        if release >= .android12L { p.append(Int32(1)) }
        if release >= .android14 { ints(15, 16, to: &p) }
        ints(17, 18, to: &p)
        if release >= .android13 { p.append(Int32(19)) }
        if release >= .android12L { p.append(Int32(20)) }
        if release >= .android13 { p.append(Int32(21)) }
        if release >= .android14 { p.append(Int32(1)); appendSurface("snapshot", to: &p); p.appendFloat(0.5) }
        if release >= .android15 {
            p.append(Int32(1)); p.append("p"); p.append("c")
            appendOptions(to: &p, release)
        }
        if release >= .android16 { p.appendStrongBinder(fragment) }
    }

    @Test func transitionInfo() throws {
        var info = TransitionInfo(type: 100, flags: 101)
        info.changes = [Self.change]
        info.roots = [.init(displayId: 102, leash: Self.surface("root"), offset: Point(x: 103, y: 104))]
        info.options = Self.options
        info.debugId = 105
        info.track = 106
        try Self.check(info, on: Self.from12) { p, release in
            Self.ints(100, 101, 1, to: &p)
            if release == .android12 {
                p.append(Int32(4)); p.append("android.window.TransitionInfo$Change")
            } else {
                p.append(Int32(1))
            }
            Self.appendChange(to: &p, release)
            if release >= .android14 { Self.ints(1, 1, 102, to: &p) }
            Self.appendSurface("root", to: &p); Self.ints(103, 104, to: &p)
            if release >= .android12L, release != .android16 { Self.appendOptions(to: &p, release) }
            if release >= .android14 { Self.ints(105, 106, to: &p) }
        }
    }

    @Test func emptyTransitionInfo() throws {
        try Self.check(TransitionInfo(type: 1), on: Self.from12) { p, release in
            Self.ints(1, 0, 0, to: &p)
            // One root before Android 14, then a list.
            if release >= .android14 { p.append(Int32(0)) } else { Self.appendSurface(nil, to: &p); Self.ints(0, 0, to: &p) }
            if release >= .android12L, release != .android16 { p.append(Int32(0)) }
            if release >= .android14 { Self.ints(-1, 0, to: &p) }
        }
    }

    @Test func transitionThumbnailIsRejected() {
        AndroidRelease.$scoped.withValue(.android12L) {
            var parcel = Parcel()
            Self.ints(1, 0, 0, 0, -1, 0, 0, 0, 0, 1, to: &parcel)
            var reader = parcel.reader()
            #expect(throws: TransitionInfoError.unsupportedThumbnail) {
                try TransitionInfo.AnimationOptions(from: &reader)
            }
        }
    }

    // MARK: - SurfaceControl.Transaction

    @Test func emptyTransaction() throws {
        try Self.check(SurfaceControl.Transaction(), on: AndroidRelease.allCases) { p, release in
            p.append(Int32(1))
            switch release {
            case .android11:
                // Synchronous, nesting, animation, three early wakeups, buffers.
                Self.ints(0, 0, 0, 0, 0, 0, 0, to: &p); p.append(Int64(-1))
                Self.ints(0, 0, 0, 0, to: &p)  // displays, listeners, layers, input windows
            case .android12, .android12L, .android13:
                Self.ints(0, 0, 0, 0, 0, 0, to: &p); p.append(Int64(0)); p.append(Int32(1))
                p.append(Int64(-1)); p.append(Int32(0))  // frame timeline
                if release == .android13 { p.append(Int64(0)) }
                p.appendStrongBinder(nil)
                Self.ints(0, 0, 0, 0, 0, to: &p)  // ..., focus requests, input windows
            case .android14, .android15:
                p.append(Int64(0)); Self.ints(0, 0, 0, 0, to: &p); p.append(Int64(0)); p.append(Int32(1))
                p.append(Int32(release == .android14 ? 28 : 44))
                p.append(Int64(-1)); p.append(Int32(0)); p.append(Int64(0)); p.append(Int32(0))
                if release == .android15 { p.append(Int64(-1)); p.append(Int64(0)) }
                p.appendStrongBinder(nil)
                // Displays, listeners, layers, focus requests, window
                // listeners, cached buffers, merged transactions.
                Self.ints(0, 0, 0, 0, 0, 0, 0, to: &p)
            case .android16:
                p.append(Int64(0)); p.append(Int32(0)); p.append(Int64(0)); p.append(Int32(1))
                p.append(Int32(44))
                p.append(Int64(-1)); p.append(Int32(0)); p.append(Int64(0)); p.append(Int32(0))
                p.append(Int64(-1)); p.append(Int64(0))
                p.appendStrongBinder(nil)
                Self.ints(0, 0, to: &p)  // may have buffers, logs calls
                // Displays, layers, focus requests, window listeners, cached
                // buffers, merged transactions.
                Self.ints(0, 0, 0, 0, 0, 0, to: &p)
                Self.ints(0, 0, 0, to: &p)  // had listeners, listeners, callbacks
            }
        }
    }

    @Test(arguments: AndroidRelease.allCases)
    func transactionFieldsRoundTrip(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in
            var transaction = SurfaceControl.Transaction()
            transaction.flags = 2 | 8 | (release < .android14 ? 1 : 0)
            transaction.desiredPresentTime = 5
            if release >= .android12 {
                transaction.applyToken = BinderToken(Self.fragment)
                transaction.frameTimeline.vsyncId = 6
                transaction.frameTimeline.inputEventId = 7
            }
            if release >= .android13 { transaction.frameTimeline.startTime = 8 }
            if release >= .android14 {
                transaction.id = .max
                transaction.frameTimeline.isUsedForRefreshRateSelection = true
                transaction.mergedTransactionIds = [9, 10]
            } else {
                transaction.synchronizesInputWindows = true
            }
            if release >= .android15 {
                transaction.frameTimeline.skippedVsyncId = 11
                transaction.frameTimeline.skippedStartTime = 12
            }
            var parcel = Parcel()
            try transaction.write(to: &parcel)
            var reader = parcel.reader()
            #expect(try SurfaceControl.Transaction(from: &reader) == transaction)
            #expect(reader.isAtEnd)
        }
    }

    @Test func releasedTransaction() throws {
        var transaction = SurfaceControl.Transaction()
        transaction.isReleased = true
        try Self.check(transaction, on: AndroidRelease.allCases) { p, _ in p.append(Int32(0)) }
    }

    /// Layers cannot be read, and must not be taken for the next argument.
    @Test func transactionWithLayersIsRejected() throws {
        AndroidRelease.$scoped.withValue(.android11) {
            var parcel = Parcel()
            Self.ints(1, 0, 0, 0, 0, 0, 0, 0, to: &parcel); parcel.append(Int64(-1))
            Self.ints(0, 0, 1, to: &parcel)
            var reader = parcel.reader()
            #expect(throws: SurfaceControl.TransactionError.unsupportedContents) {
                try SurfaceControl.Transaction(from: &reader)
            }
        }
    }
}
