@testable import AndroidFramework
import Binder
import Testing

/// The `android.window` types of back gestures, starting windows, task
/// fragments and transitions, against field lists taken from each release's
/// Java `writeToParcel`.
@Suite struct WindowOrganizerTypeTests {

    /// Writes as `expected` on each release from the one that added the type,
    /// and reads back to what writes the same. On Android 16 it is equal too.
    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, from first: AndroidRelease, sourceLocation: SourceLocation = #_sourceLocation,
        expected: (inout Parcel, AndroidRelease) throws -> Void
    ) throws {
        for release in AndroidRelease.allCases where release >= first {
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
                if release == .android16 { #expect(read == value, sourceLocation: sourceLocation) }
            }
        }
    }

    private static func ints(_ values: Int32..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    /// Reading `fill` as `type` throws.
    private static func rejects<T: BinderParcelable>(
        _ type: T.Type, on release: AndroidRelease = .android16, sourceLocation: SourceLocation = #_sourceLocation,
        _ fill: (inout Parcel) throws -> Void
    ) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in
            var parcel = Parcel()
            try fill(&parcel)
            var reader = parcel.reader()
            #expect(throws: (any Error).self, sourceLocation: sourceLocation) { try T(from: &reader) }
        }
    }

    private static let first = BinderStub(descriptor: "first")
    private static let second = BinderStub(descriptor: "second")
    private static let third = BinderStub(descriptor: "third")
    private static let fourth = BinderStub(descriptor: "fourth")
    private static let surface = SurfaceControl(name: "leash", width: 10, height: 20, layer: nil)
    private static let frame = Rect(left: 1, top: 2, right: 3, bottom: 4)
    private static let container = WindowContainerToken(binder: BinderStub(descriptor: "container"))
    private static let task = ActivityManager.RunningTaskInfo(id: 42, task: TaskInfo(taskId: 42, token: container))

    /// `writeTypedObject`.
    private static func object(_ value: some BinderParcelable, to p: inout Parcel) throws {
        p.append(Int32(1))
        try value.write(to: &p)
    }

    // MARK: - Frames and sizes

    @Test func clientWindowFrames() throws {
        var frames = ClientWindowFrames(
            frame: Self.frame, displayFrame: Rect(left: 5, top: 6, right: 7, bottom: 8)
        )
        frames.parentFrame = Rect(left: 9, top: 10, right: 11, bottom: 12)
        frames.attachedFrame = Rect(left: 13, top: 14, right: 15, bottom: 16)
        frames.isParentFrameClippedByDisplayCutout = true
        frames.compatScale = 0.5
        frames.sequence = 17
        try Self.check(frames, from: .android12) { p, release in
            Self.ints(1, 2, 3, 4, 5, 6, 7, 8, to: &p)
            guard release >= .android13 else {
                Self.ints(0, 0, 0, 0, to: &p)
                return
            }
            Self.ints(9, 10, 11, 12, to: &p)
            if release >= .android14 { Self.ints(1, 13, 14, 15, 16, to: &p) }
            p.append(Int32(1))
            if release >= .android14 { p.appendFloat(0.5) }
            if release >= .android16 { p.append(Int32(17)) }
        }
    }

    /// Releases before 13 have the backdrop, which the others lose.
    @Test func backdropFrame() throws {
        try AndroidRelease.$scoped.withValue(.android12L) { () throws in
            var frames = ClientWindowFrames(), p = Parcel()
            frames.backdropFrame = Self.frame
            try frames.write(to: &p)
            var reader = p.reader()
            #expect(try ClientWindowFrames(from: &reader) == frames)
            #expect(reader.isAtEnd)
        }
    }

    @Test func sizeConfigurationBuckets() throws {
        var buckets = SizeConfigurationBuckets(horizontal: [600], smallest: [320, 720])
        buckets.screenLayoutSizes = [2]
        buckets.isScreenLayoutLongSet = true
        try Self.check(buckets, from: .android12) { p, release in
            Self.ints(release >= .android12L ? 0x1D : 5, 1, 600, 2, 320, 720, to: &p)
            if release >= .android12L { Self.ints(1, 2, to: &p) }
        }
        try Self.check(SizeConfigurationBuckets(vertical: [1]), from: .android12) { p, _ in
            Self.ints(2, 1, 1, to: &p)
        }
        try Self.check(SizeConfigurationBuckets(), from: .android12) { p, _ in p.append(Int32(0)) }
    }

    // MARK: - Callbacks

    @Test func onBackInvokedCallbackInfo() throws {
        var info = OnBackInvokedCallbackInfo(callback: Self.first, priority: 1)
        info.isAnimationCallback = true
        info.overrideBehavior = 2
        try Self.check(info, from: .android13) { p, release in
            p.appendStrongBinder(Self.first)
            p.append(Int32(1))
            if release >= .android14 { p.append(Int32(1)) }
            if release >= .android16 { p.append(Int32(2)) }
        }
        #expect(info != OnBackInvokedCallbackInfo(callback: Self.second, priority: 1))
    }

    @Test func screenCaptureListener() throws {
        try Self.check(ScreenCapture.ScreenCaptureListener(listener: Self.first), from: .android14) { p, _ in
            p.append(Int32(1))
            p.appendStrongBinder(Self.first)
        }
        try Self.check(ScreenCapture.ScreenCaptureListener(listener: nil), from: .android14) { p, _ in
            p.append(Int32(0))
        }
    }

    @Test func displayAreaAppearedInfo() throws {
        let area = DisplayAreaInfo(token: Self.container, displayId: 1, featureId: 2)
        try Self.check(DisplayAreaAppearedInfo(displayAreaInfo: area, leash: Self.surface), from: .android12) { p, _ in
            try Self.object(area, to: &p)
            try Self.object(Self.surface, to: &p)
        }
    }

    // MARK: - Starting windows

    @Test func startingWindowInfo() throws {
        let activity = ActivityInfo(), insets = InsetsState(), layout = WindowManager.LayoutParams()
        var info = StartingWindowInfo(taskInfo: Self.task)
        info.taskBounds = Self.frame
        info.targetActivityInfo = activity
        info.typeParameter = 5
        info.mainWindowLayoutParams = layout
        info.splashScreenThemeResourceId = 6
        info.isKeyguardOccluded = true
        info.requestedVisibleTypes = 7
        info.appToken = Self.first
        info.windowlessStartingSurfaceCallback = Self.second
        info.rootSurface = Self.surface

        // Through Android 15 there can be a window underneath as well.
        var older = info
        older.topOpaqueWindowInsetsState = insets
        older.topOpaqueWindowLayoutParams = layout
        older.requestedVisibilities = [0: true, 21: false]

        func expected(_ p: inout Parcel, _ release: AndroidRelease, older: Bool) throws {
            try Self.object(Self.task, to: &p)
            if release >= .android15 { Self.ints(1, 2, 3, 4, to: &p) }
            try Self.object(activity, to: &p)
            p.append(Int32(5))
            if release < .android16 {
                if older {
                    try Self.object(insets, to: &p)
                    try Self.object(layout, to: &p)
                } else {
                    Self.ints(0, 0, to: &p)
                }
            }
            try Self.object(layout, to: &p)
            Self.ints(6, 1, 0, to: &p)
            if release >= .android14 {
                p.append(Int32(7))
                p.appendStrongBinder(Self.first)
                p.appendStrongBinder(Self.second)
                try Self.object(Self.surface, to: &p)
            } else if release >= .android12L {
                let count = release == .android12L ? 22 : 24
                var visibilities = [Int32](repeating: 0, count: count)
                if older { (visibilities[0], visibilities[21]) = (1, -1) }
                p.append(Int32(count))
                for visibility in visibilities { p.append(visibility) }
            }
        }
        try Self.check(info, from: .android12) { try expected(&$0, $1, older: false) }
        for release in AndroidRelease.allCases where release >= .android12 && release < .android16 {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expectedParcel = Parcel(), parcel = Parcel(), again = Parcel()
                try expected(&expectedParcel, release, older: true)
                try older.write(to: &parcel)
                #expect(parcel == expectedParcel, "\(release)")
                var reader = parcel.reader()
                let read = try StartingWindowInfo(from: &reader)
                #expect(reader.isAtEnd)
                if release == .android12L || release == .android13 {
                    #expect(read.requestedVisibilities == [0: true, 21: false])
                }
                try read.write(to: &again)
                #expect(again == expectedParcel, "\(release)")
            }
        }
    }

    @Test func rejectsTaskSnapshots() throws {
        try AndroidRelease.$scoped.withValue(.android16) { () throws in
            var p = Parcel()
            // No task, bounds, activity, type, layout, theme, keyguard, then a snapshot.
            Self.ints(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, to: &p)
            var reader = p.reader()
            #expect(throws: StartingWindowInfoError.unsupportedTaskSnapshot) { try StartingWindowInfo(from: &reader) }
        }
    }

    /// Java reads them into an array of a fixed size.
    @Test func rejectsVisibilitiesOfAnotherSize() throws {
        for (release, count) in [(AndroidRelease.android12L, Int32(24)), (.android13, 22)] {
            try Self.rejects(StartingWindowInfo.self, on: release) { p in
                Self.ints(0, 0, 0, 0, 0, 0, 0, 0, 0, count, to: &p)
                for _ in 0 ..< count { p.append(Int32(0)) }
            }
        }
    }

    @Test func startingWindowRemovalInfo() throws {
        var info = StartingWindowRemovalInfo(taskId: 1)
        info.windowAnimationLeash = Self.surface
        info.mainFrame = Self.frame
        info.playsRevealAnimation = true
        info.deferRemoveMode = 1
        info.roundedCornerRadius = 2.5
        info.removesImmediately = true
        try Self.check(info, from: .android12L) { p, release in
            p.append(Int32(1))
            try Self.object(Self.surface, to: &p)
            Self.ints(1, 1, 2, 3, 4, 1, 1, to: &p)
            if release >= .android14 { p.appendFloat(2.5); Self.ints(0, 1, to: &p) }
        }
    }

    // MARK: - Task fragments

    @Test func taskFragmentTransaction() throws {
        var fragment = TaskFragmentInfo(fragmentToken: Self.first, token: Self.container)
        fragment.runningActivityCount = 3
        fragment.isVisible = true
        fragment.activities = [Self.second, Self.third]
        fragment.inRequestedTaskFragmentActivities = [Self.third]
        fragment.positionInParent = Point(x: 4, y: 5)
        fragment.isTaskFragmentClearedForPip = true
        fragment.minimumDimensions = Point(x: 6, y: 7)
        fragment.isTopNonFinishingChild = true
        var parent = TaskFragmentParentInfo()
        parent.displayId = 8
        parent.taskId = 9
        parent.isVisible = true
        parent.decorSurface = Self.surface
        let errors = Bundle(["operation": .int(1)]), intent = Intent()
        var change = TaskFragmentTransaction.Change(type: 2)
        change.taskFragmentToken = Self.first
        change.taskFragmentInfo = fragment
        change.taskId = 10
        change.errorCallbackToken = Self.second
        change.errorBundle = errors
        change.activityIntent = intent
        change.activityToken = Self.third
        change.taskFragmentParentInfo = parent
        change.surfaceControl = Self.surface
        change.otherActivityToken = Self.fourth

        let transaction = TaskFragmentTransaction(token: Self.fourth, changes: [change, .init(type: 3)])
        try Self.check(transaction, from: .android14) { p, release in
            p.appendStrongBinder(Self.fourth)
            Self.ints(2, 1, 2, to: &p)
            p.appendStrongBinder(Self.first)

            p.append(Int32(1))
            p.appendStrongBinder(Self.first)
            try Self.object(Self.container, to: &p)
            try Configuration().write(to: &p)
            Self.ints(3, 1, 2, to: &p)
            p.appendStrongBinder(Self.second)
            p.appendStrongBinder(Self.third)
            p.append(Int32(1))
            p.appendStrongBinder(Self.third)
            Self.ints(4, 5, 0, 1, 0, 6, 7, to: &p)
            if release >= .android16 { p.append(Int32(1)) }

            p.append(Int32(10))
            p.appendStrongBinder(Self.second)
            try errors.write(to: &p)
            try Self.object(intent, to: &p)
            p.appendStrongBinder(Self.third)

            p.append(Int32(1))
            try Configuration().write(to: &p)
            p.append(Int32(8))
            if release >= .android16 { p.append(Int32(9)) }
            p.append(Int32(1))
            if release >= .android15 {
                p.append(Int32(0))
                try Self.object(Self.surface, to: &p)
                try Self.object(Self.surface, to: &p)
                p.appendStrongBinder(Self.fourth)
            }

            Self.ints(1, 3, to: &p)
            p.appendStrongBinder(nil)
            Self.ints(0, 0, to: &p)
            p.appendStrongBinder(nil)
            Self.ints(-1, 0, to: &p)
            p.appendStrongBinder(nil)
            p.append(Int32(0))
            if release >= .android15 { p.append(Int32(0)); p.appendStrongBinder(nil) }
        }
    }

    /// Order and identity count, as they do for Java's lists of binders.
    @Test func comparesBinderLists() {
        var one = TaskFragmentInfo(fragmentToken: nil, token: nil), other = one
        one.activities = [Self.first, Self.second]
        other.activities = [Self.first, Self.second]
        #expect(one == other)
        other.activities = [Self.second, Self.first]
        #expect(one != other)
        other.activities = [Self.first]
        #expect(one != other)
    }

    // MARK: - Transitions

    @Test func remoteTransition() throws {
        let full = RemoteTransition(transition: Self.first, appThread: Self.second, debugName: "name")
        try Self.check(full, from: .android12L) { p, release in
            p.append(Int32(release >= .android14 ? 6 : 2))
            p.appendStrongBinder(Self.first)
            p.appendStrongBinder(Self.second)
            if release >= .android14 { p.append("name") }
        }
        try Self.check(RemoteTransition(transition: Self.first), from: .android12L) { p, _ in
            p.append(Int32(0))
            p.appendStrongBinder(Self.first)
        }
        try Self.rejects(RemoteTransition.self) { p in
            p.append(Int32(0))
            p.appendStrongBinder(nil)
        }
    }

    @Test func transitionRequestInfo() throws {
        var display = TransitionRequestInfo.DisplayChange(displayId: 3)
        display.endBounds = Self.frame
        display.startRotation = 0
        display.endRotation = 1
        display.isPhysicalDisplayChanged = true
        var info = TransitionRequestInfo(type: 6, triggerTask: Self.task)
        info.pipChange = .init(taskFragmentToken: Self.container, taskInfo: Self.task)
        info.remoteTransition = RemoteTransition(transition: Self.first)
        info.displayChange = display
        info.flags = 7
        info.debugId = 8
        try Self.check(info, from: .android12) { p, release in
            let present: Int32 = release >= .android15 ? 0x1E : release >= .android13 ? 0xE : 6
            Self.ints(present, 6, to: &p)
            try Self.object(Self.task, to: &p)
            if release >= .android16 {
                p.append(Int32(1))
                try Self.object(Self.container, to: &p)
                try Self.object(Self.task, to: &p)
            } else if release >= .android15 {
                try Self.object(Self.task, to: &p)
            }
            if release >= .android12L { Self.ints(1, 0, to: &p) }
            p.appendStrongBinder(Self.first)
            if release >= .android13 { Self.ints(1, 0x24, 3, 1, 1, 2, 3, 4, 0, 1, to: &p) }
            if release >= .android15 { Self.ints(7, 8, to: &p) }
        }
        try Self.check(TransitionRequestInfo(type: 1), from: .android12) { p, release in
            Self.ints(0, 1, to: &p)
            if release >= .android15 { Self.ints(0, -1, to: &p) }
        }
    }
}
