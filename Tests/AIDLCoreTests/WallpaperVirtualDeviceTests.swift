@testable import AndroidFramework
import Binder
import Testing

/// `WallpaperDescription`, `VibrationAttributes`, and the virtual camera,
/// virtual sensor and remote animation types, against field lists taken from
/// each release's Java `writeToParcel`.
@Suite struct WallpaperVirtualDeviceTests {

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

    private static func text(_ string: String?, to parcel: inout Parcel) {
        parcel.append(Int32(1))
        parcel.appendString8(string)
    }

    // MARK: - WallpaperDescription

    @Test func wallpaperDescription() throws {
        var wallpaper = WallpaperDescription(component: .init(packageName: "p", className: "c"), id: "id")
        wallpaper.thumbnail = "content://thumbnail"
        wallpaper.title = "Title"
        wallpaper.description = ["One", "Two"]
        wallpaper.contextUri = "https://example.com"
        wallpaper.contextDescription = "More"
        wallpaper.content = PersistableBundle(["k": .int(1)])
        wallpaper.cropHints = [0: Rect(left: 1, top: 2, right: 3, bottom: 4), 3: Rect(left: 5, top: 6, right: 7, bottom: 8)]
        wallpaper.sampleSize = 2
        try Self.check(wallpaper, on: [.android16], whole: .android16) { p, _ in
            p.append("p"); p.append("c"); p.appendString8("id")
            try Uri("content://thumbnail").write(to: &p)
            Self.text("Title", to: &p)
            p.append(Int32(2)); Self.text("One", to: &p); Self.text("Two", to: &p)
            try Uri("https://example.com").write(to: &p)
            Self.text("More", to: &p)
            try PersistableBundle(["k": .int(1)]).write(to: &p)
            Self.ints(1, 1, 2, 3, 4, 0, 0, 1, 5, 6, 7, 8, to: &p)
            p.appendFloat(2)
        }
        try Self.check(WallpaperDescription(), on: [.android16], whole: .android16) { p, _ in
            Self.ints(-1, -1, 0, to: &p); Self.text(nil, to: &p)
            Self.ints(0, 0, to: &p); Self.text(nil, to: &p)
            Self.ints(0, 0, 0, 0, 0, to: &p)  // content, crop hints
            p.appendFloat(1)
        }
    }

    // MARK: - VibrationAttributes

    @Test func vibrationAttributes() throws {
        var attributes = VibrationAttributes(usage: 0x12, flags: 3)
        attributes.originalAudioUsage = 4
        attributes.category = 5
        attributes.audioAttributes = AudioAttributes(usage: 6)
        try Self.check(attributes, on: AndroidRelease.allCases) { p, release in
            switch release {
            case .android11:
                Self.ints(0x12, 3, to: &p); p.append("android.media.AudioAttributes")
                try AudioAttributes(usage: 6).write(to: &p)
            case .android15: Self.ints(0x12, 4, 3, 5, to: &p)
            default: Self.ints(0x12, 4, 3, to: &p)
            }
        }
        try Self.check(VibrationAttributes(), on: [.android11], whole: .android11) { p, _ in Self.ints(0, 0, -1, to: &p) }
    }

    // MARK: - Virtual devices

    private static let device = BinderStub(descriptor: "android.companion.virtual.IVirtualDevice")
    private static let token = BinderStub(descriptor: "token")

    @Test func virtualSensor() throws {
        var sensor = VirtualSensor(handle: 1, type: 2, name: "Accelerometer", virtualDevice: Self.device, token: Self.token)
        sensor.flags = 3
        try Self.check(sensor, on: Self.releases(from: .android14), whole: .android16) { p, release in
            Self.ints(1, 2, to: &p); p.appendString8("Accelerometer")
            if release >= .android16 { p.append(Int32(3)) }
            p.appendStrongBinder(Self.device); p.appendStrongBinder(Self.token)
        }
    }

    @Test func virtualSensorEvent() throws {
        let event = VirtualSensorEvent(values: [0.5, 1], timestampNanos: 7)
        try Self.check(event, on: Self.releases(from: .android14), whole: .android14) { p, _ in
            Self.ints(2, 2, to: &p); p.appendFloat(0.5); p.appendFloat(1); p.append(Int64(7))
        }
        var parcel = Parcel()
        Self.ints(2, 1, 0, 0, 0, to: &parcel)
        var reader = parcel.reader()
        #expect(throws: ParcelError.self) { try VirtualSensorEvent(from: &reader) }
    }

    @Test func virtualCamera() throws {
        let stream = VirtualCameraStreamConfig(width: 1, height: 2, format: 3, maximumFramesPerSecond: 4)
        var camera = VirtualCameraConfig(
            name: "Camera", callback: Self.token, streamConfigurations: [stream], sensorOrientation: 90, lensFacing: 1
        )
        func expected(_ p: inout Parcel, _ release: AndroidRelease) {
            p.appendString8("Camera"); p.appendStrongBinder(Self.token)
            p.append(Int32(1)); p.append("android.companion.virtual.camera.VirtualCameraStreamConfig")
            Self.ints(1, 2, 3, 4, 90, 1, to: &p)
        }
        try Self.check(camera, on: Self.releases(from: .android15), whole: .android15, expected: expected)
        // Java cannot read the same one twice.
        camera.streamConfigurations = [stream, stream]
        try Self.check(camera, on: [.android16], expected: expected)
    }

    // MARK: - Remote animations

    private static func named(_ name: String, to p: inout Parcel, _ release: AndroidRelease) {
        if release >= .android12 { p.append(Int32(1)) } else { p.append(name) }
    }

    private static func appendSurface(_ name: String, to p: inout Parcel, _ release: AndroidRelease) {
        named("android.view.SurfaceControl", to: &p, release)
        p.appendString8(name); ints(0, 0, 0, to: &p)
    }

    private static func rect(_ first: Int32) -> Rect {
        Rect(left: first, top: first + 1, right: first + 2, bottom: first + 3)
    }

    private static func appendRect(_ first: Int32, to p: inout Parcel, _ release: AndroidRelease) {
        named("android.graphics.Rect", to: &p, release)
        ints(first, first + 1, first + 2, first + 3, to: &p)
    }

    @Test func remoteAnimationTarget() throws {
        var target = RemoteAnimationTarget(taskId: 1, mode: 2, leash: SurfaceControl(name: "leash", layer: nil))
        target.isTranslucent = true; target.clipRect = Self.rect(10); target.contentInsets = Self.rect(20)
        target.prefixOrderIndex = 3; target.position = Point(x: 4, y: 5); target.localBounds = Self.rect(30)
        target.sourceContainerBounds = Self.rect(40); target.screenSpaceBounds = Self.rect(50)
        target.windowConfiguration = WindowConfiguration(); target.isNotInRecents = true
        target.startLeash = SurfaceControl(name: "start", layer: nil); target.startBounds = Self.rect(60)
        target.allowsEnterPictureInPicture = true; target.windowType = 6; target.hasAnimatingParent = true
        target.backgroundColor = 7; target.showsBackdrop = true; target.willShowImeOnTarget = true
        target.rotationChange = 8
        try Self.check(target, on: AndroidRelease.allCases, whole: .android16) { p, release in
            Self.ints(1, 2, to: &p); Self.appendSurface("leash", to: &p, release); p.append(Int32(1))
            Self.appendRect(10, to: &p, release); Self.appendRect(20, to: &p, release)
            p.append(Int32(3)); Self.named("android.graphics.Point", to: &p, release); Self.ints(4, 5, to: &p)
            for first: Int32 in [30, 40, 50] { Self.appendRect(first, to: &p, release) }
            Self.named("android.app.WindowConfiguration", to: &p, release)
            try WindowConfiguration().write(to: &p)
            p.append(Int32(1)); Self.appendSurface("start", to: &p, release); Self.appendRect(60, to: &p, release)
            guard release >= .android12 else { return }
            p.append(Int32(0))  // task
            if release >= .android12L { p.append(Int32(1)) }
            p.append(Int32(6))
            if release >= .android12L { p.append(Int32(1)) }
            if release >= .android13 { p.append(Int32(7)) }
            if release >= .android14 { Self.ints(1, 1, 8, to: &p) }
        }
    }

    /// Everything that can be null, which is `-1` by name and `0` otherwise.
    @Test func emptyRemoteAnimationTarget() throws {
        try Self.check(
            RemoteAnimationTarget(taskId: 1, mode: 0, leash: nil), on: [.android11, .android12], whole: .android11
        ) { p, release in
            let null: Int32 = release == .android11 ? -1 : 0
            Self.ints(1, 0, null, 0, null, null, 0, null, null, null, null, null, 0, null, null, to: &p)
            if release >= .android12 { Self.ints(0, -1, to: &p) }
        }
    }

    @Test func remoteAnimationDefinition() throws {
        let adapter = RemoteAnimationAdapter(
            runner: Self.token, duration: 1, statusBarTransitionDelay: 2, changeNeedsSnapshot: true,
            callingApplication: Self.device
        )
        func append(_ p: inout Parcel, _ release: AndroidRelease) {
            p.appendStrongBinder(Self.token); p.append(Int64(1)); p.append(Int64(2)); p.append(Int32(1))
            if release >= .android12L { p.appendStrongBinder(Self.device) }
        }
        try Self.check(adapter, on: AndroidRelease.allCases, whole: .android16, expected: append)
        let definition = RemoteAnimationDefinition([9: .init(adapter, activityTypeFilter: 3), 6: .init(nil)])
        try Self.check(definition, on: AndroidRelease.allCases, whole: .android16) { p, release in
            Self.ints(2, 6, 1, release == .android11 ? -1 : 0, 0, to: &p)
            Self.ints(9, 1, to: &p); Self.named("android.view.RemoteAnimationAdapter", to: &p, release)
            append(&p, release); p.append(Int32(3))
        }
    }
}
