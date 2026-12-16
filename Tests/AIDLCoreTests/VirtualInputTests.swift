@testable import AndroidFramework
import Binder
import Testing

/// The `android.hardware.input` types and `WifiClient`, against field lists
/// taken from each release's Java `writeToParcel`.
@Suite struct VirtualInputTests {

    private static func releases(from first: AndroidRelease) -> [AndroidRelease] {
        AndroidRelease.allCases.filter { $0 >= first }
    }

    /// Writes as `expected` on each release from the one that added the type,
    /// and reads back to what writes the same. On Android 16 it is equal too.
    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, from first: AndroidRelease, sourceLocation: SourceLocation = #_sourceLocation,
        expected: (inout Parcel, AndroidRelease) throws -> Void
    ) throws {
        for release in releases(from: first) {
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

    private static func floats(_ values: Float..., to parcel: inout Parcel) {
        for value in values { parcel.appendFloat(value) }
    }

    // MARK: - Events

    @Test func mouseEvents() throws {
        try Self.check(VirtualMouseButtonEvent(action: 11, buttonCode: 2, eventTimeNanos: 7), from: .android13) {
            Self.ints(11, 2, to: &$0)
            if $1 >= .android14 { $0.append(Int64(7)) }
        }
        try Self.check(VirtualMouseRelativeEvent(relativeX: 1, relativeY: 2, eventTimeNanos: 7), from: .android13) {
            Self.floats(1, 2, to: &$0)
            if $1 >= .android14 { $0.append(Int64(7)) }
        }
        try Self.check(
            VirtualMouseScrollEvent(xAxisMovement: 0.5, yAxisMovement: -1, eventTimeNanos: 7), from: .android13
        ) {
            Self.floats(0.5, -1, to: &$0)
            if $1 >= .android14 { $0.append(Int64(7)) }
        }
        try Self.check(VirtualRotaryEncoderScrollEvent(scrollAmount: 0.5, eventTimeNanos: 7), from: .android16) { p, _ in
            p.appendFloat(0.5); p.append(Int64(7))
        }
    }

    @Test func touchEvent() throws {
        let event = VirtualTouchEvent(
            pointerId: 1, toolType: 5, action: 2, x: 3, y: 4, pressure: 5, majorAxisSize: 6, eventTimeNanos: 7
        )
        try Self.check(event, from: .android13) {
            Self.ints(1, 5, 2, to: &$0); Self.floats(3, 4, 5, 6, to: &$0)
            if $1 >= .android14 { $0.append(Int64(7)) }
        }
        // Java's `Float.NaN`, for what was not given.
        try Self.check(VirtualTouchEvent(pointerId: 1, action: 0, x: 3, y: 4), from: .android13) {
            Self.ints(1, 1, 0, to: &$0); Self.floats(3, 4, to: &$0); Self.ints(0x7FC0_0000, 0x7FC0_0000, to: &$0)
            if $1 >= .android14 { $0.append(Int64(0)) }
        }
    }

    @Test func stylusEvents() throws {
        try Self.check(VirtualStylusButtonEvent(action: 12, buttonCode: 64, eventTimeNanos: 7), from: .android15) { p, _ in
            Self.ints(12, 64, to: &p); p.append(Int64(7))
        }
        let event = VirtualStylusMotionEvent(
            toolType: 4, action: 2, x: 1, y: 3, pressure: 5, tiltX: 6, tiltY: 8, eventTimeNanos: 7
        )
        try Self.check(event, from: .android15) { p, _ in
            Self.ints(4, 2, 1, 3, 5, 6, 8, to: &p); p.append(Int64(7))
        }
    }

    // MARK: - Configurations

    @Test func deviceConfigs() throws {
        let device = VirtualInputDeviceConfig(name: "device", vendorId: 1, productId: 2, associatedDisplayId: 3)
        func expected(_ p: inout Parcel, _: AndroidRelease) { Self.ints(1, 2, 3, to: &p); p.appendString8("device") }
        try Self.check(VirtualDpadConfig(device: device), from: .android14, expected: expected)
        try Self.check(VirtualMouseConfig(device: device), from: .android14, expected: expected)
        try Self.check(VirtualRotaryEncoderConfig(device: device), from: .android16, expected: expected)
        try Self.check(VirtualKeyboardConfig(device: device, languageTag: "fr-FR", layoutType: "azerty"), from: .android14) {
            expected(&$0, $1); $0.appendString8("fr-FR"); $0.appendString8("azerty")
        }
        try Self.check(VirtualNavigationTouchpadConfig(device: device, width: 4, height: 5), from: .android14) {
            expected(&$0, $1); Self.ints(5, 4, to: &$0)
        }
        try Self.check(VirtualTouchscreenConfig(device: device, width: 4, height: 5), from: .android14) {
            expected(&$0, $1); Self.ints(4, 5, to: &$0)
        }
        try Self.check(VirtualStylusConfig(device: device, width: 4, height: 5), from: .android15) {
            expected(&$0, $1); Self.ints(4, 5, to: &$0)
        }
        var parcel = Parcel()
        Self.ints(1, 2, 3, to: &parcel); parcel.appendString8(nil)
        var reader = parcel.reader()
        #expect(throws: ParcelError.self) { try VirtualDpadConfig(from: &reader) }
    }

    // MARK: - Devices

    @Test func hostUsiVersion() throws {
        try Self.check(HostUsiVersion(major: 2, minor: 1), from: .android14) { p, _ in Self.ints(2, 1, to: &p) }
    }

    @Test func inputSensorInfo() throws {
        var info = InputSensorInfo(name: "n", vendor: "v", version: 1, handle: 2, type: 4, stringType: "gyro", id: 12)
        info.maxRange = 1.5; info.resolution = 2.5; info.power = 3.5; info.minDelay = 5
        info.fifoReservedEventCount = 6; info.fifoMaxEventCount = 7; info.requiredPermission = "permission"
        info.maxDelay = 10; info.flags = 11
        try Self.check(info, from: .android12) { p, _ in
            p.append("n"); p.append("v"); Self.ints(1, 2, 4, to: &p); Self.floats(1.5, 2.5, 3.5, to: &p)
            Self.ints(5, 6, 7, to: &p); p.append("gyro"); p.append("permission"); Self.ints(10, 11, 12, to: &p)
        }
    }

    @Test func keyboardLayoutSelectionResult() throws {
        try Self.check(KeyboardLayoutSelectionResult(layoutDescriptor: "fr", selectionCriteria: 1), from: .android15) { p, _ in
            p.append(Int32(1)); p.append("fr"); p.append(Int32(1))
        }
        try Self.check(KeyboardLayoutSelectionResult(layoutDescriptor: nil, selectionCriteria: 4), from: .android15) { p, _ in
            Self.ints(0, 4, to: &p)
        }
    }

    @Test func keyGlyphMap() throws {
        let map = KeyGlyphMap(
            componentName: ComponentName(packageName: "p", className: "c"), keyGlyphs: [9: 90, 8: 80],
            modifierGlyphs: [1: 10], functionRowKeys: [5, 4],
            hardwareShortcuts: [.init(modifierState: 2, keyCode: 6): 60, .init(modifierState: 1, keyCode: 7): 70]
        )
        try Self.check(map, from: .android16) { p, _ in
            p.append("android.content.ComponentName"); p.append("p"); p.append("c")
            Self.ints(2, 8, 80, 9, 90, to: &p)
            Self.ints(1, 1, 10, to: &p)
            Self.ints(2, 2, 5, 4, to: &p)
            Self.ints(2, 2, to: &p)
            for (modifiers, key, result) in [(1, 7, 70), (2, 6, 60)] as [(Int32, Int32, Int32)] {
                // `VAL_PARCELABLE`, its size, the class and the fields.
                var value = Parcel()
                value.append("android.hardware.input.KeyGlyphMap$KeyCombination")
                Self.ints(modifiers, key, to: &value)
                Self.ints(4, Int32(value.count), to: &p)
                p.append("android.hardware.input.KeyGlyphMap$KeyCombination")
                // `VAL_INTEGER`.
                Self.ints(modifiers, key, 1, result, to: &p)
            }
        }
        // A function row that is not of the size before it.
        var parcel = Parcel()
        parcel.append("android.content.ComponentName"); parcel.append("p"); parcel.append("c")
        Self.ints(0, 0, 2, 1, 5, 0, 0, to: &parcel)
        var reader = parcel.reader()
        #expect(throws: ParcelError.self) { try KeyGlyphMap(from: &reader) }
    }

    // MARK: - WifiClient

    @Test func wifiClient() throws {
        let address = try #require(MacAddress("02:00:00:00:00:01"))
        let client = WifiClient(macAddress: address, apInstanceIdentifier: "wlan1", disconnectReason: 3)
        try Self.check(client, from: .android11) {
            $0.append("android.net.MacAddress"); try address.write(to: &$0)
            if $1 >= .android12 { $0.append("wlan1") }
            if $1 >= .android16 { $0.append(Int32(3)) }
        }
    }
}
