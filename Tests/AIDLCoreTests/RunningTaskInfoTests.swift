@testable import AndroidFramework
import Binder
import Testing

/// `RunningTaskInfo` and the types inside it, against field lists taken from
/// each release's Java `writeToParcel`, written out here per release rather
/// than derived from the implementation's gating.
@Suite struct RunningTaskInfoTests {

    private let token = BinderStub(descriptor: "android.window.IWindowContainerToken")
    private let cookie = BinderStub(descriptor: "cookie")

    private var task: ActivityManager.RunningTaskInfo {
        var task = TaskInfo(taskId: 42, token: WindowContainerToken(binder: token))
        task.userId = 10
        task.isRunning = true
        task.baseActivity = ComponentName(packageName: "com.example", className: "com.example.Main")
        task.numActivities = 1
        task.lastActiveTime = 5000
        task.resizeMode = 2
        task.topActivityType = 1
        task.isResizeable = true
        task.launchCookies = [TaskInfo.LaunchCookie(cookie)]
        return ActivityManager.RunningTaskInfo(id: 42, task: task)
    }

    // MARK: Expected bytes

    private func rect(_ parcel: inout Parcel) {
        for _ in 0 ..< 4 { parcel.append(Int32(0)) }
    }

    private func configuration(_ release: AndroidRelease, _ parcel: inout Parcel) {
        parcel.appendFloat(1)
        parcel.append(Int32(0)); parcel.append(Int32(0))  // mcc, mnc
        if release == .android11 { parcel.append("android.os.LocaleList") } else { parcel.append(Int32(1)) }
        parcel.appendString8("")
        parcel.append(Int32(0))  // userSetLocale
        for _ in 0 ..< 17 { parcel.append(Int32(0)) }  // touchscreen ... compatSmallestScreenWidthDp
        switch release {
        case .android11:
            parcel.append(Int32(4))  // VAL_PARCELABLE
            parcel.append("android.app.WindowConfiguration")
            parcel.append("android.graphics.Rect"); rect(&parcel)
            parcel.appendNullString()  // appBounds
            parcel.append(Int32(0)); parcel.append(Int32(0)); parcel.append(Int32(0)); parcel.append(Int32(-1))
            parcel.append(Int32(0))  // displayWindowingMode
        case .android12, .android12L:
            rect(&parcel); parcel.append(Int32(0)); rect(&parcel)
            parcel.append(Int32(0)); parcel.append(Int32(0)); parcel.append(Int32(0)); parcel.append(Int32(-1))
            parcel.append(Int32(0))  // displayWindowingMode
        case .android13, .android14:
            rect(&parcel); parcel.append(Int32(0)); rect(&parcel)
            parcel.append(Int32(0)); parcel.append(Int32(0)); parcel.append(Int32(0)); parcel.append(Int32(-1))
            parcel.append(Int32(0))  // displayWindowingMode
            parcel.append(Int32(-1))  // displayRotation
        case .android15, .android16:
            rect(&parcel); parcel.append(Int32(0)); rect(&parcel)
            parcel.append(Int32(0)); parcel.append(Int32(0)); parcel.append(Int32(0)); parcel.append(Int32(-1))
            parcel.append(Int32(-1))  // displayRotation
        }
        parcel.append(Int32(0)); parcel.append(Int32(0))  // assetsSeq, seq
        if release >= .android12 { parcel.append(Int32.max) }  // fontWeightAdjustment
        if release >= .android14 { parcel.append(Int32(-1)) }  // grammaticalGender
    }

    private func expected(_ release: AndroidRelease) -> Parcel {
        var p = Parcel()
        let no = Int32(0), yes = Int32(1), unset = Int32(-1)
        p.append(Int32(42))  // RunningTaskInfo.id
        p.append(Int32(10))  // userId
        if release == .android11 { p.append(unset) }  // stackId
        p.append(Int32(42))  // taskId
        if release == .android16 { p.append(no) }  // effectiveUid
        p.append(no)  // displayId
        p.append(yes)  // isRunning
        p.append(no)  // baseIntent
        p.append("com.example"); p.append("com.example.Main")
        p.appendNullString(); p.appendNullString(); p.appendNullString()
        p.append(Int32(1)); p.append(Int64(5000))  // numActivities, lastActiveTime
        p.append(no)  // taskDescription
        switch release {
        case .android11:
            p.append(no)  // supportsSplitScreenMultiWindow
            p.append(Int32(2)); configuration(release, &p); p.appendStrongBinder(token); p.append(Int32(1))
            p.append(no)  // pictureInPictureParams
            p.append(no)  // topActivityInfo
            p.append(yes)  // isResizeable
        case .android12:
            p.append(no); p.append(no)  // supportsSplitScreenMultiWindow, supportsMultiWindow
            p.append(Int32(2)); configuration(release, &p); p.appendStrongBinder(token); p.append(Int32(1))
            p.append(no)  // pictureInPictureParams
            p.append(no)  // displayCutoutInsets
            p.append(no)  // topActivityInfo
            p.append(yes)  // isResizeable
            p.append(Int32(1)); p.appendStrongBinder(cookie)
            p.append(no); p.append(unset)  // positionInParent, parentTaskId
            p.append(no); p.append(no); p.append(no)  // isFocused, isVisible, topActivityInSizeCompat
            p.append(no)  // locusId
        case .android12L:
            p.append(no); p.append(no)  // supportsSplitScreenMultiWindow, supportsMultiWindow
            p.append(Int32(2)); configuration(release, &p); p.appendStrongBinder(token); p.append(Int32(1))
            p.append(no)  // pictureInPictureParams
            p.append(no)  // displayCutoutInsets
            p.append(no)  // topActivityInfo
            p.append(yes)  // isResizeable
            p.append(Int32(1)); p.appendStrongBinder(cookie)
            p.append(no); p.append(unset)  // positionInParent, parentTaskId
            p.append(no); p.append(no)  // isFocused, isVisible
            p.append(yes); p.append(no)  // isSleeping, topActivityInSizeCompat
            p.append(no); p.append(Int32(7))  // locusId, displayAreaFeatureId
        case .android13:
            p.append(no); p.append(no)
            p.append(Int32(2)); configuration(release, &p); p.appendStrongBinder(token); p.append(Int32(1))
            p.append(no)  // pictureInPictureParams
            p.append(no); p.append(unset)  // shouldDockBigOverlays, launchIntoPipHostTaskId
            p.append(no); p.append(no)  // displayCutoutInsets, topActivityInfo
            p.append(yes)  // isResizeable
            p.append(unset); p.append(unset); p.append(unset)  // minWidth, minHeight, defaultMinSize
            p.append(Int32(1)); p.appendStrongBinder(cookie)
            p.append(no); p.append(unset)
            p.append(no); p.append(no)  // isFocused, isVisible
            p.append(no); p.append(no); p.append(no)  // isSleeping, inSizeCompat, letterboxEducation
            p.append(no); p.append(unset); p.append(no)  // locusId, displayAreaFeatureId, cameraCompatControlState
        case .android14:
            p.append(no)  // supportsMultiWindow
            p.append(Int32(2)); configuration(release, &p); p.appendStrongBinder(token); p.append(Int32(1))
            p.append(no)
            p.append(no); p.append(unset); p.append(unset)  // shouldDock, launchIntoPip, lastParentTaskIdBeforePip
            p.append(no); p.append(no)
            p.append(yes)
            p.append(unset); p.append(unset); p.append(unset)
            p.append(Int32(1)); p.appendStrongBinder(cookie)
            p.append(no); p.append(unset)
            p.append(no); p.append(no); p.append(no)  // isFocused, isVisible, isVisibleRequested
            p.append(no); p.append(no); p.append(no)  // isSleeping, inSizeCompat, letterboxEducation
            p.append(no); p.append(unset); p.append(no)
            p.append(no); p.append(no)  // letterbox double tap
            for _ in 0 ..< 4 { p.append(unset) }  // letterbox position and size
        case .android15:
            p.append(no)
            p.append(Int32(2)); configuration(release, &p); p.appendStrongBinder(token); p.append(Int32(1))
            p.append(no)
            p.append(no); p.append(unset); p.append(unset)
            p.append(no); p.append(no)
            p.append(yes)
            p.append(unset); p.append(unset); p.append(unset)
            p.append(Int32(1)); p.appendStrongBinder(cookie)
            p.append(no); p.append(unset)
            p.append(no); p.append(no); p.append(no)  // isFocused, isVisible, isVisibleRequested
            p.append(no)  // isSleeping
            p.append(no); p.append(unset)  // locusId, displayAreaFeatureId
            p.append(no)  // isTopActivityTransparent
            p.append(no)  // appCompatTaskInfo
        case .android16:
            p.append(no)
            p.append(Int32(2)); configuration(release, &p); p.appendStrongBinder(token); p.append(Int32(1))
            p.append(no)
            p.append(no); p.append(unset); p.append(unset)
            p.append(no); p.append(no)
            p.append(yes)
            p.append(unset); p.append(unset); p.append(unset)
            p.append(Int32(1)); p.appendStrongBinder(cookie)
            p.append(no); p.append(unset)
            p.append(no); p.append(no); p.append(no); p.append(no)  // ..., isVisibleRequested, isTopActivityNoDisplay
            p.append(no)  // isSleeping
            p.append(no); p.append(unset)
            p.append(no); p.append(no)  // isTopActivityTransparent, isActivityStackTransparent
            p.append(no); p.append(no)  // lastNonFullscreenBounds, capturedLink
            p.append(Int64(0)); p.append(no); p.append(Int64(0))
            p.append(no)  // appCompatTaskInfo
            p.append(no)  // topActivityMainWindowFrame
        }
        return p
    }

    @Test(arguments: AndroidRelease.allCases)
    func matchesJava(release: AndroidRelease) throws {
        var task = task
        if release == .android12L { task.isSleeping = true; task.displayAreaFeatureId = 7 }
        try AndroidRelease.$scoped.withValue(release) {
            var parcel = Parcel()
            try task.write(to: &parcel)
            #expect(parcel.bytes == expected(release).bytes)
            var reader = parcel.reader()
            let read = try ActivityManager.RunningTaskInfo(from: &reader)
            #expect(reader.isAtEnd)
            var sent = task
            if release == .android11 { sent.launchCookies = [] }
            #expect(read == sent)
            #expect(read.taskId == 42)
        }
    }

    @Test func missingTokenIsRejected() {
        var parcel = Parcel()
        #expect(throws: TaskInfoError.missingToken) { try TaskInfo(taskId: 1).write(to: &parcel) }
    }

    // MARK: Nested types

    private func roundTrip<Value: BinderParcelable & Equatable>(_ value: Value, _ release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var parcel = Parcel()
            try value.write(to: &parcel)
            var reader = parcel.reader()
            #expect(try Value(from: &reader) == value, "\(Value.self) on \(release)")
            #expect(reader.isAtEnd)
        }
    }

    @Test(arguments: AndroidRelease.allCases)
    func populatedTaskRoundTrips(release: AndroidRelease) throws {
        var description = ActivityManager.TaskDescription(label: "Mail", icon: Icon(.resource(packageName: "com.example", id: 0x7F08_0001)))
        description.iconFilename = "/data/system_ce/0/recent_images/42_task_icon.png"
        description.colorPrimary = -16_776_961
        if release >= .android12 { description.colorBackgroundFloating = -1 }
        if release >= .android15 { description.systemBarsAppearance = 8 }

        var pip = PictureInPictureParams()
        pip.aspectRatio = Rational(numerator: 16, denominator: 9)
        pip.sourceRectHint = Rect(left: 0, top: 0, right: 1600, bottom: 900)
        pip.userActions = [
            RemoteAction(
                icon: Icon(.uri("content://example/icon")), title: "Pause", contentDescription: nil,
                actionIntent: PendingIntent(target: BinderStub(descriptor: "android.content.IIntentSender"))
            ),
        ]
        if release >= .android12 { pip.autoEnterEnabled = true }
        if release >= .android13 { pip.title = "Video"; pip.expandedAspectRatio = Rational(numerator: 1, denominator: 2) }

        var configuration = Configuration()
        configuration.locales = LocaleList("en-US,fr-FR")
        configuration.densityDpi = 420
        configuration.windowConfiguration.bounds = Rect(left: 0, top: 0, right: 1080, bottom: 2400)
        configuration.windowConfiguration.appBounds = Rect(left: 0, top: 100, right: 1080, bottom: 2300)
        configuration.windowConfiguration.windowingMode = 1
        if release < .android15 { configuration.windowConfiguration.displayWindowingMode = 1 }
        if release >= .android12 { configuration.windowConfiguration.maxBounds = Rect(left: 0, top: 0, right: 1080, bottom: 2400) }

        var task = TaskInfo(taskId: 7, token: WindowContainerToken(binder: token))
        task.baseIntent = Intent(action: "android.intent.action.MAIN")
        task.taskDescription = description
        task.pictureInPictureParams = pip
        task.configuration = configuration
        if release >= .android12 {
            task.positionInParent = Point(x: 10, y: 20)
            task.topActivityLocusId = LocusId("chat")
            task.displayCutoutInsets = Rect(left: 0, top: 80, right: 0, bottom: 0)
        }
        if release >= .android15 {
            var compat = AppCompatTaskInfo()
            compat.flags = [.letterboxed, .userFullscreenOverride]
            task.appCompatTaskInfo = compat
        }
        if release >= .android16 { task.capturedLink = "https://example.com" }
        try roundTrip(ActivityManager.RunningTaskInfo(id: 7, task: task), release)
    }

    @Test func iconLayouts() throws {
        var expected = Parcel()
        expected.append(Int32(3))  // TYPE_DATA
        expected.append(Int32(5)); expected.append(Int32(5)); expected.append(Int32(0))  // length, blob length, in place
        expected.appendRaw([1, 2, 3, 4, 5])
        expected.append(Int32(0)); expected.append(Int32(5))  // no tint, SRC_IN
        var parcel = Parcel()
        try Icon(.data([1, 2, 3, 4, 5])).write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)

        var tinted = Icon(.resource(packageName: "android", id: 17_301_543, useMonochrome: true, insetScale: 0.5))
        tinted.tintList = ColorStateList(stateSpecs: [[16_842_910], []], colors: [-1, -16_777_216])
        try roundTrip(tinted, .android15)
        try AndroidRelease.$scoped.withValue(.android14) {
            var parcel = Parcel()
            try tinted.write(to: &parcel)
            // No monochrome flag or inset scale before Android 15.
            var reader = parcel.reader()
            #expect(try Icon(from: &reader).content == .resource(packageName: "android", id: 17_301_543))
        }

        let bitmap = Bitmap(colorType: 4, width: 1, height: 1, rowBytes: 4, pixels: .bytes([0xFF, 0, 0, 0xFF]))
        try roundTrip(Icon(.bitmap(bitmap)), .android16)
        try roundTrip(Icon(.adaptiveBitmap(bitmap)), .android11)
    }

    @Test func pictureInPictureLayoutPerRelease() throws {
        let action = RemoteAction(
            icon: Icon(.uri(nil)), title: "Play", contentDescription: "Play video",
            actionIntent: PendingIntent(target: BinderStub(descriptor: "android.content.IIntentSender"))
        )
        var params = PictureInPictureParams()
        params.userActions = [action]
        func actionBytes(_ parcel: inout Parcel) {
            parcel.append(Int32(4)); parcel.appendNullString(); parcel.append(Int32(0)); parcel.append(Int32(5))
            parcel.append(Int32(1)); parcel.appendString8("Play")
            parcel.append(Int32(1)); parcel.appendString8("Play video")
            parcel.appendStrongBinder(action.actionIntent.target)
            parcel.append(Int32(1)); parcel.append(Int32(1))
        }
        try AndroidRelease.$scoped.withValue(.android11) {
            var expected = Parcel()
            expected.append(Int32(0))  // aspect ratio
            expected.append(Int32(1)); expected.append(Int32(1))  // present, one action
            expected.append("android.app.RemoteAction"); actionBytes(&expected)
            expected.append(Int32(0))  // source rect hint
            var parcel = Parcel()
            try params.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
        }
        try AndroidRelease.$scoped.withValue(.android13) {
            var expected = Parcel()
            expected.append(Int32(0)); expected.append(Int32(0))  // aspect ratios
            expected.append(Int32(1)); expected.append(Int32(1)); expected.append(Int32(1)); actionBytes(&expected)
            expected.append(Int32(0)); expected.append(Int32(0))  // close action, source rect hint
            for _ in 0 ..< 5 { expected.append(Int32(0)) }  // auto enter ... launch into PiP
            var parcel = Parcel()
            try params.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
        }
    }

    @Test func appCompatFlagsMapToAndroid15Booleans() throws {
        var info = AppCompatTaskInfo()
        info.flags = [.inSizeCompat, .letterboxed, .systemFullscreenOverride]
        try AndroidRelease.$scoped.withValue(.android15) {
            var expected = Parcel()
            for value: Int32 in [0, 1, 0, 0, 0, 1, 0] { expected.append(value) }
            for _ in 0 ..< 4 { expected.append(Int32(-1)) }
            expected.append(Int32(0)); expected.append(Int32(1))  // user, system fullscreen override
            expected.append(Int32(1)); expected.append(Int32(0)); expected.append(Int32(0))  // camera compat
            var parcel = Parcel()
            try info.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
        }
        try roundTrip(info, .android15)
        try roundTrip(info, .android16)
    }
}
