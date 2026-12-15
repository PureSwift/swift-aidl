import Binder
import SystemPackage
import Testing
@testable import AndroidFramework

/// Input parcelables against their Java and native `writeToParcel` layouts.
@Suite struct InputTests {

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

    // MARK: - Channels

    private static let token = BinderStub(descriptor: "token")
    private static let host = BinderStub(descriptor: "android.view.IInputMonitorHost")
    private static let file = FileDescriptor(rawValue: 1)
    private static let channel = InputChannel(.init(name: "main", token: token, fileDescriptor: file))

    private static func appendChannel(to p: inout Parcel, _ release: AndroidRelease) {
        p.append(Int32(1))
        switch release {
        case .android11:
            p.append(bitPattern: UInt32(0x6E69_616D))  // "main", then NUL padded to four
            p.append(Int32(0))
            p.appendStrongBinder(token)
            p.append(fileDescriptor: file)
        case .android12, .android12L, .android13, .android14:
            p.appendStrongBinder(token)
            p.append("main")
            p.append(fileDescriptor: file)
        case .android15, .android16:
            // The size, name (4 + 12), file (4 + 4 + 24) and token (24 + 4).
            p.append(Int32(4 + 16 + 32 + 28))
            p.append("main")
            p.append(Int32(1)); p.append(Int32(0))  // present, with no comm channel
            p.append(fileDescriptor: file)
            p.appendStrongBinder(token)
        }
    }

    @Test func inputChannel() throws {
        try Self.check(Self.channel) { Self.appendChannel(to: &$0, $1) }
        try Self.check(InputChannel()) { p, _ in p.append(Int32(0)) }
    }

    @Test func inputChannelReadsEveryField() throws {
        for release in AndroidRelease.allCases {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var parcel = Parcel()
                Self.appendChannel(to: &parcel, release)
                var reader = parcel.reader()
                #expect(try InputChannel(from: &reader) == Self.channel)
            }
        }
    }

    @Test(arguments: ["", "abc", "abcd", "é😀"])
    func inputChannelName(_ name: String) throws {
        for release in AndroidRelease.allCases {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                let channel = InputChannel(.init(name: name, token: Self.token, fileDescriptor: Self.file))
                var parcel = Parcel()
                try channel.write(to: &parcel)
                var reader = parcel.reader()
                #expect(try InputChannel(from: &reader) == channel)
                #expect(reader.isAtEnd)
            }
        }
    }

    /// A later version of `InputChannelCore` can add fields at the end.
    @Test func inputChannelSkipsNewFields() throws {
        var parcel = Parcel()
        parcel.append(Int32(1)); parcel.append(Int32(4 + 16 + 32 + 28 + 4))
        parcel.append("main"); parcel.append(Int32(1)); parcel.append(Int32(0))
        parcel.append(fileDescriptor: Self.file)
        parcel.appendStrongBinder(Self.token)
        parcel.append(Int32(99))
        parcel.append(Int32(7))  // what follows the channel
        var reader = parcel.reader()
        #expect(try InputChannel(from: &reader) == Self.channel)
        #expect(try reader.readInt32() == 7)
    }

    @Test func malformedInputChannel() {
        for size: Int32 in [-1, 0, 3, 6, 4, 40, 4096, .max] {
            Self.rejects(InputChannel.self) { p in
                p.append(Int32(1)); p.append(size)
                p.append("main"); p.append(Int32(1)); p.append(Int32(0))
                p.append(fileDescriptor: Self.file)
                p.appendStrongBinder(Self.token)
            }
        }
        // A name with no end.
        Self.rejects(InputChannel.self, on: .android11) { Self.ints(1, 0x6E69_616D, to: &$0) }
        for release in AndroidRelease.allCases {
            Self.rejects(InputChannel.self, on: release) { p in
                p.append(Int32(1))
                if release >= .android12 && release < .android15 { p.appendStrongBinder(nil) }
                for _ in 0 ..< 30 { p.append(Int32(0)) }
            }
        }
    }

    @Test func inputMonitor() throws {
        let surface = SurfaceControl(name: nil, width: 1, height: 2, layer: nil)
        let monitor = InputMonitor(inputChannel: Self.channel, host: Self.host, surface: surface)
        try Self.check(monitor) { p, release in
            p.append(Int32(1))
            Self.appendChannel(to: &p, release)
            p.appendStrongBinder(Self.host)
            if release >= .android14 { Self.ints(1, -1, 1, 2, 0, to: &p) }
        }
        var parcel = Parcel()
        try monitor.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try InputMonitor(from: &reader) == monitor)
        Self.rejects(InputMonitor.self) { Self.ints(0, 0, 0, to: &$0) }
    }

    // MARK: - Input methods

    @Test func inputBindResult() throws {
        let session = BinderStub(descriptor: "com.android.internal.inputmethod.IInputMethodSession")
        let accessibility = BinderStub(descriptor: "com.android.internal.inputmethod.IAccessibilityInputMethodSession")
        let result = InputBindResult(
            result: 0, method: session, accessibilitySessions: [9: accessibility, -2: session], channel: Self.channel,
            id: "com.example/.Ime", sequence: 4, screenMatrix: [1, 0, 5], isSuppressingSpellChecker: true)
        try Self.check(result) { p, release in
            p.append(Int32(0))
            p.appendStrongBinder(session)
            if release >= .android13 {
                p.append(Int32(2))
                p.append(Int32(-2)); p.appendStrongBinder(session)
                p.append(Int32(9)); p.appendStrongBinder(accessibility)
            }
            p.append(Int32(1))
            Self.appendChannel(to: &p, release)
            p.append("com.example/.Ime")
            p.append(Int32(4))
            if [.android11, .android13, .android14].contains(release) {
                p.append(Int32(3)); Self.floats(1, 0, 5, to: &p)
            }
            if release >= .android12 { p.append(true) }
        }
        try AndroidRelease.$scoped.withValue(.android14) {
            var parcel = Parcel()
            try result.write(to: &parcel)
            var reader = parcel.reader()
            #expect(try InputBindResult(from: &reader) == result)
        }
    }

    @Test func failedInputBindResult() throws {
        try Self.check(InputBindResult(result: 6)) { p, release in
            p.append(Int32(6))
            p.appendStrongBinder(nil)
            if release >= .android13 { p.append(Int32(-1)) }
            p.append(Int32(0))
            p.appendNullString()
            p.append(Int32(-1))
            if [.android11, .android13, .android14].contains(release) { p.append(Int32(-1)) }
            if release >= .android12 { p.append(false) }
        }
    }

    @Test func inputBindResultWithHugeSessionCount() {
        Self.rejects(InputBindResult.self) { p in
            p.append(Int32(0))
            p.appendStrongBinder(nil)
            p.append(Int32.max)
        }
    }

    // MARK: - Events

    /// Two fingers, with one earlier sample.
    private static var motionEvent: MotionEvent {
        var first = MotionEvent.PointerCoords(x: 10, y: 20)
        first.axes[2] = 0.5  // AXIS_PRESSURE
        var last = first
        last.x = 11
        last.axes[63] = 3
        last.isResampled = true
        var event = MotionEvent(
            action: 2, pointers: [.init(id: 0, toolType: 1), .init(id: 3, toolType: 2)],
            samples: [
                .init(eventTime: 100, coordinates: [first, .init()]),
                .init(eventTime: 200, coordinates: [last, .init(axes: [1: 0])]),
            ])
        event.id = 21
        event.deviceId = 22
        event.source = 0x1002
        event.displayId = 23
        event.hmac = Array(1 ... 32)
        event.actionButton = 24
        event.flags = 25
        event.edgeFlags = 26
        event.metaState = 27
        event.buttonState = 28
        event.classification = 2
        event.transform = .init(scaleX: 2, skewX: 3, translationX: 4, skewY: 5, scaleY: 6, translationY: 7)
        event.xPrecision = 8
        event.yPrecision = 9
        event.rawXCursorPosition = 12
        event.displayOrientation = 4
        event.displayWidth = 1080
        event.displayHeight = 2400
        event.rawTransform.translationX = 13
        event.downTime = 50
        return event
    }

    private static func appendMotionEvent(to p: inout Parcel, _ release: AndroidRelease) {
        ints(1, 2, 2, 21, 22, 0x1002, 23, to: &p)  // token, pointers, samples
        p.append(bytes: Array(1 ... 32))
        ints(2, 24, 25, 26, 27, 28, 2, to: &p)
        if release == .android11 {
            floats(2, 6, 4, 7, to: &p)
        } else {
            floats(2, 3, 4, 5, 6, 7, to: &p)
        }
        floats(8, 9, 12, to: &p)
        p.append(Int32(0x7FC0_0000))  // std::numeric_limits<float>::quiet_NaN()
        switch release {
        case .android11: break
        case .android12: ints(1080, 2400, to: &p)
        case .android12L: ints(4, 1080, 2400, to: &p)
        default: floats(1, 0, 13, 0, 1, 0, to: &p)
        }
        p.append(Int64(50))
        ints(0, 1, 3, 2, to: &p)
        func coordinates(_ bits: UInt64, _ values: [Float], resampled: Bool = false) {
            p.append(Int64(bitPattern: bits))
            for value in values { p.appendFloat(value) }
            if release >= .android14 { p.append(resampled) }
        }
        p.append(Int64(100))
        coordinates(0xE000_0000_0000_0000, [10, 20, 0.5])
        coordinates(0, [])
        p.append(Int64(200))
        coordinates(0xE000_0000_0000_0001, [11, 20, 0.5, 3], resampled: true)
        coordinates(0x4000_0000_0000_0000, [0])
    }

    @Test func motionEvent() throws {
        try Self.check(Self.motionEvent) { Self.appendMotionEvent(to: &$0, $1) }
        try Self.check(InputEvent.motion(Self.motionEvent)) { Self.appendMotionEvent(to: &$0, $1) }
    }

    @Test func motionEventReadsEveryField() throws {
        for release in AndroidRelease.allCases {
            try AndroidRelease.$scoped.withValue(release) { () throws in
                var expected = Self.motionEvent
                if release == .android11 { expected.transform.skewX = 0; expected.transform.skewY = 0 }
                if release != .android12L { expected.displayOrientation = 0 }
                if release != .android12 && release != .android12L {
                    expected.displayWidth = 0
                    expected.displayHeight = 0
                }
                if release < .android13 { expected.rawTransform = .init() }
                if release < .android14 { expected.samples[1].coordinates[0].isResampled = false }
                var parcel = Parcel()
                Self.appendMotionEvent(to: &parcel, release)
                var reader = parcel.reader()
                #expect(try MotionEvent(from: &reader) == expected, "\(release)")
            }
        }
    }

    @Test func motionEventsThatCannotBeWritten() {
        func refuses(_ error: MotionEvent.LayoutError, _ change: (inout MotionEvent) -> Void) {
            var event = Self.motionEvent
            change(&event)
            #expect(throws: error) {
                var parcel = Parcel()
                try event.write(to: &parcel)
            }
        }
        refuses(.pointerCount(0)) { $0.pointers = [] }
        refuses(.pointerCount(17)) { $0.pointers = Array(repeating: .init(id: 0), count: 17) }
        refuses(.sampleCount(0)) { $0.samples = [] }
        refuses(.sampleCount(65_536)) { $0.samples = Array(repeating: $0.samples[0], count: 65_536) }
        refuses(.coordinateCount(1)) { $0.samples[1].coordinates.removeLast() }
        refuses(.hmacSize(0)) { $0.hmac = [] }
        refuses(.axes) { $0.samples[0].coordinates[0].axes[64] = 1 }
        refuses(.axes) { $0.samples[0].coordinates[0].axes[-1] = 1 }
        refuses(.axes) { event in
            for axis in 0 ..< Int32(31) { event.samples[0].coordinates[0].axes[axis] = 1 }
        }
    }

    @Test func malformedMotionEvent() {
        for (pointers, samples) in [(0, 1), (17, 1), (-1, 1), (1, 0), (1, 65_536), (1, -1), (.max, .max)] as [(Int32, Int32)] {
            Self.rejects(MotionEvent.self) { p in
                Self.ints(1, pointers, samples, to: &p)
                for _ in 0 ..< 100 { p.append(Int32(0)) }
            }
        }
        // The most of each, with nothing after them.
        Self.rejects(MotionEvent.self) { Self.ints(1, 16, 65_535, to: &$0) }
        // An HMAC of another length.
        Self.rejects(MotionEvent.self) { p in
            Self.ints(1, 1, 1, 0, 0, 0, 0, to: &p)
            p.append(bytes: Array(repeating: 0, count: 28))
            for _ in 0 ..< 100 { p.append(Int32(0)) }
        }
        // More axes than fit.
        Self.rejects(MotionEvent.self) { p in
            Self.ints(1, 1, 1, 0, 0, 0, 0, to: &p)
            p.append(bytes: Array(repeating: 0, count: 32))
            for _ in 0 ..< 7 + 6 + 4 + 6 + 2 + 2 + 2 { p.append(Int32(0)) }
            p.append(Int64(0x7FFF_FFFF))  // 31 axes
            for _ in 0 ..< 100 { p.append(Int32(0)) }
        }
    }

    @Test func inputEvent() throws {
        let key = KeyEvent(action: 0, keyCode: 66, characters: "x")
        try Self.check(InputEvent.key(key)) { p, _ in try key.write(to: &p) }
        var parcel = Parcel()
        try key.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try InputEvent(from: &reader) == .key(key))
        for token: Int32 in [0, 3, -1] {
            Self.rejects(InputEvent.self) { p in
                p.append(token)
                for _ in 0 ..< 100 { p.append(Int32(0)) }
            }
        }
    }

    @Test func verifiedInputEvent() throws {
        var key = VerifiedInputEvent.Key(action: 1, keyCode: 66)
        key.downTimeNanos = 5
        key.flags = 6
        key.scanCode = 7
        key.metaState = 8
        key.repeatCount = 9
        var event = VerifiedInputEvent(.key(key))
        event.deviceId = 2
        event.eventTimeNanos = 3
        event.source = 0x101
        event.displayId = 4
        try Self.check(event) { p, _ in
            Self.ints(1, 2, to: &p); p.append(Int64(3)); Self.ints(0x101, 4, to: &p)
            p.append(Int32(1)); p.append(Int64(5)); Self.ints(6, 66, 7, 8, 9, to: &p)
        }

        var motion = VerifiedInputEvent.Motion(actionMasked: 2, rawX: 10, rawY: 20)
        motion.downTimeNanos = 5
        motion.flags = 6
        motion.metaState = 7
        motion.buttonState = 8
        event.details = .motion(motion)
        try Self.check(event) { p, _ in
            Self.ints(2, 2, to: &p); p.append(Int64(3)); Self.ints(0x101, 4, to: &p)
            Self.floats(10, 20, to: &p)
            p.append(Int32(2)); p.append(Int64(5)); Self.ints(6, 7, 8, to: &p)
        }
        var parcel = Parcel()
        try event.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try VerifiedInputEvent(from: &reader) == event)

        Self.rejects(VerifiedInputEvent.self) { p in
            for _ in 0 ..< 30 { p.append(Int32(0)) }
        }
    }
}
