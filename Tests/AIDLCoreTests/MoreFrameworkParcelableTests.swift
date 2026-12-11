@testable import AndroidFramework
import Binder
import Testing

/// `MagnificationSpec`, `SyncableFlag`, `TextAttribute`, `AutofillValue`,
/// `WallpaperColors`, `HdmiDeviceInfo` and `InputMethodSubtype`, as their Java
/// `writeToParcel` writes them.
@Suite struct MoreFrameworkParcelableTests {

    /// Writes `value`, checks the bytes, and reads it back to the end.
    private func roundTrip<T: BinderParcelable & Equatable>(_ value: T, _ expected: Parcel) throws {
        var parcel = Parcel()
        try value.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try T(from: &reader) == value)
        #expect(reader.isAtEnd)
    }

    @Test func magnificationSpecMatchesJava() throws {
        var expected = Parcel()
        for value: Float in [2, 10.5, -4] { expected.append(bitPattern: value.bitPattern) }
        try roundTrip(MagnificationSpec(scale: 2, offsetX: 10.5, offsetY: -4), expected)
    }

    @Test func syncableFlagMatchesJava() throws {
        var expected = Parcel()
        expected.append("core_graphics"); expected.append("blur"); expected.append("true")
        expected.append(Int32(1)); expected.append(Int32(0))
        try roundTrip(SyncableFlag(namespace: "core_graphics", name: "blur", value: "true", isDynamic: true), expected)
    }

    @Test func textAttributeMatchesJava() throws {
        let extras = PersistableBundle(["source": .string("ime")])
        var expected = Parcel()
        expected.appendStringArray(["漢字", "感じ"])
        try extras.write(to: &expected)
        try roundTrip(TextAttribute(textConversionSuggestions: ["漢字", "感じ"], extras: extras), expected)

        var empty = Parcel()
        empty.appendStringArray([])
        empty.append(Int32(-1))  // null extras
        try roundTrip(TextAttribute(), empty)
    }

    @Test func autofillValueMatchesJava() throws {
        var text = Parcel()
        text.append(Int32(1)); text.append(Int32(1)); text.appendString8("Jane")
        try roundTrip(AutofillValue.text("Jane"), text)

        var toggle = Parcel()
        toggle.append(Int32(2)); toggle.append(Int32(1))
        try roundTrip(AutofillValue.toggle(true), toggle)

        var list = Parcel()
        list.append(Int32(3)); list.append(Int32(4))
        try roundTrip(AutofillValue.list(4), list)

        var date = Parcel()
        date.append(Int32(4)); date.append(Int64(1_700_000_000_000))
        try roundTrip(AutofillValue.date(1_700_000_000_000), date)
    }

    @Test func autofillValueRejectsUnknownType() throws {
        var parcel = Parcel()
        parcel.append(Int32(0))
        var reader = parcel.reader()
        #expect(throws: AutofillValueError.unknownType(0)) { try AutofillValue(from: &reader) }
    }

    @Test(arguments: AndroidRelease.allCases)
    func wallpaperColorsMatchesJava(release: AndroidRelease) throws {
        let colors = WallpaperColors(
            mainColors: [Int32(bitPattern: 0xFF33_6699), Int32(bitPattern: 0xFFFF_FFFF)],
            allColors: release >= .android12 ? [Int32(bitPattern: 0xFFFF_FFFF): 10, Int32(bitPattern: 0xFF33_6699): 90] : [:],
            colorHints: 1
        )
        var expected = Parcel()
        expected.append(Int32(2)); expected.append(Int32(bitPattern: 0xFF33_6699)); expected.append(Int32(-1))
        if release >= .android12 {
            // Sorted by color: 0xFF336699 is below 0xFFFFFFFF (-1) as `int32`.
            expected.append(Int32(2))
            expected.append(Int32(bitPattern: 0xFF33_6699)); expected.append(Int32(90))
            expected.append(Int32(-1)); expected.append(Int32(10))
        }
        expected.append(Int32(1))
        try AndroidRelease.$scoped.withValue(release) { try roundTrip(colors, expected) }
    }

    @Test(arguments: AndroidRelease.allCases)
    func hdmiCecDeviceMatchesJava(release: AndroidRelease) throws {
        let cec = HdmiDeviceInfo.CEC(
            logicalAddress: 4, deviceType: 4, vendorId: 0x00_0039, powerStatus: 0,
            displayName: "Player", cecVersion: release >= .android12 ? 6 : 5
        )
        let device = HdmiDeviceInfo(kind: .cec(cec), physicalAddress: 0x1000, portId: 1)
        var expected = Parcel()
        expected.append(Int32(0)); expected.append(Int32(0x1000)); expected.append(Int32(1))
        expected.append(Int32(4)); expected.append(Int32(4)); expected.append(Int32(0x39)); expected.append(Int32(0))
        expected.append("Player")
        if release >= .android12 { expected.append(Int32(6)) }
        try AndroidRelease.$scoped.withValue(release) { try roundTrip(device, expected) }
    }

    @Test func hdmiOtherKindsMatchJava() throws {
        var mhl = Parcel()
        mhl.append(Int32(1)); mhl.append(Int32(0x2000)); mhl.append(Int32(2)); mhl.append(Int32(7)); mhl.append(Int32(8))
        try roundTrip(HdmiDeviceInfo(kind: .mhl(deviceId: 7, adopterId: 8), physicalAddress: 0x2000, portId: 2), mhl)

        var port = Parcel()
        port.append(Int32(2)); port.append(Int32(0x3000)); port.append(Int32(3))
        try roundTrip(HdmiDeviceInfo(kind: .hardwarePort, physicalAddress: 0x3000, portId: 3), port)

        var inactive = Parcel()
        inactive.append(Int32(100)); inactive.append(Int32(0xFFFF)); inactive.append(Int32(-1))
        try roundTrip(HdmiDeviceInfo.inactive, inactive)

        var unknown = Parcel()
        unknown.append(Int32(3)); unknown.append(Int32(0)); unknown.append(Int32(0))
        var reader = unknown.reader()
        #expect(throws: HdmiDeviceInfoError.unknownType(3)) { try HdmiDeviceInfo(from: &reader) }
    }

    @Test(arguments: AndroidRelease.allCases)
    func inputMethodSubtypeMatchesJava(release: AndroidRelease) throws {
        var subtype = InputMethodSubtype(
            nameResId: 0x7F01_0001, iconResId: 0x7F02_0002, locale: "en_US", languageTag: "en-US",
            mode: "keyboard", extraValue: "AsciiCapable", hashCode: 12345, subtypeId: 99, isAsciiCapable: true
        )
        if release >= .android14 {
            subtype.nameOverride = "English"
            subtype.physicalKeyboardLanguageTag = "en-US"
            subtype.physicalKeyboardLayoutType = "qwerty"
        }
        if release >= .android16 {
            subtype.layoutLabelResId = 0x7F01_0003
            subtype.layoutLabelNonLocalized = "QWERTY"
        }
        var expected = Parcel()
        expected.append(Int32(0x7F01_0001))
        if release >= .android14 {
            expected.append(Int32(1)); expected.appendString8("English")
            if release >= .android16 {
                expected.append(Int32(0x7F01_0003))
                expected.append(Int32(1)); expected.appendString8("QWERTY")
            }
            expected.appendString8("en-US"); expected.appendString8("qwerty")
        }
        expected.append(Int32(0x7F02_0002))
        for string in ["en_US", "en-US", "keyboard", "AsciiCapable"] { expected.append(string) }
        for value: Int32 in [0, 0, 12345, 99, 1] { expected.append(value) }
        try AndroidRelease.$scoped.withValue(release) { try roundTrip(subtype, expected) }
    }
}
