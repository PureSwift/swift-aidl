@testable import AndroidFramework
import Binder
import Testing

/// `InputMethodInfo`, its compressed subtypes and `InputMethodInfoSafeList`,
/// as their Java `writeToParcel` lays them out.
@Suite struct InputMethodInfoTests {

    private func info(_ release: AndroidRelease) -> InputMethodInfo {
        var info = InputMethodInfo()
        info.id = "com.example/.Keyboard"
        info.settingsActivityName = "Settings"
        info.isDefaultResId = 0x7F01_0001
        info.supportsSwitchingToNextInputMethod = true
        info.service.priority = 4
        info.subtypes = InputMethodSubtypeArray(count: 2, decompressedSize: 300, compressedData: [0x1F, 0x8B, 8])
        if release >= .android12 {
            info.suppressesSpellChecker = true
            info.showInInputMethodPicker = false
            info.handledConfigChanges = 0x20
        }
        if release >= .android13 {
            info.supportsInlineSuggestionsWithTouchExploration = true
            info.supportsStylusHandwriting = true
        }
        if release >= .android14 { info.stylusHandwritingSettingsActivity = "Stylus" }
        if release >= .android15 {
            info.languageSettingsActivityName = "Languages"
            info.isVirtualDeviceOnly = true
            info.supportsConnectionlessStylusHandwriting = true
        }
        return info
    }

    @Test(arguments: AndroidRelease.allCases)
    func inputMethodInfoMatchesJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            let info = info(release)
            var expected = Parcel()
            expected.append("com.example/.Keyboard")
            expected.append("Settings")
            if release >= .android15 { expected.appendString8("Languages") }
            expected.append(Int32(0x7F01_0001))
            for value: Int32 in [0, 1, 0] { expected.append(value) }  // auxiliary, switching, inline suggestions
            if release >= .android13 { expected.append(Int32(1)) }  // touch exploration
            if release >= .android12 { expected.append(Int32(1)); expected.append(Int32(0)) }  // spell checker, picker
            expected.append(Int32(0))  // VR only
            if release >= .android15 { expected.append(Int32(1)) }  // virtual device only
            try info.service.write(to: &expected)  // no presence marker
            expected.append(Int32(2)); expected.append(Int32(300)); expected.append(bytes: [0x1F, 0x8B, 8])
            if release >= .android12 { expected.append(Int32(0x20)) }
            if release >= .android13 { expected.append(Int32(1)) }  // stylus handwriting
            if release >= .android15 { expected.append(Int32(1)) }  // connectionless
            if release >= .android14 { expected.appendString8("Stylus") }

            var parcel = Parcel()
            try info.write(to: &parcel)
            #expect(parcel.bytes == expected.bytes)
            var reader = parcel.reader()
            #expect(try InputMethodInfo(from: &reader) == info)
            #expect(reader.isAtEnd)
        }
    }

    @Test func subtypeArraysMatchJava() throws {
        for array in [
            InputMethodSubtypeArray(),
            InputMethodSubtypeArray(count: 3, decompressedSize: 0, compressedData: nil),  // no data, so empty
        ] {
            var parcel = Parcel()
            try array.write(to: &parcel)
            #expect(parcel.bytes == [0, 0, 0, 0])
            var reader = parcel.reader()
            #expect(try InputMethodSubtypeArray(from: &reader) == InputMethodSubtypeArray())
        }
        var negative = Parcel()
        negative.append(Int32(-1))
        var reader = negative.reader()
        #expect(throws: ParcelError.invalidLength(-1)) { try InputMethodSubtypeArray(from: &reader) }
    }

    @Test(arguments: AndroidRelease.allCases)
    func subtypesEncodeAsATypedArray(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            let subtypes = [InputMethodSubtype(locale: "en_US", mode: "keyboard"), InputMethodSubtype(locale: "fr")]
            var expected = Parcel()
            expected.append(Int32(2))
            for subtype in subtypes { expected.append(Int32(1)); try subtype.write(to: &expected) }
            let data = try InputMethodSubtypeArray.encode(subtypes)
            #expect(data == expected.bytes)
            #expect(try InputMethodSubtypeArray.decode(data) == subtypes)
        }
    }

    @Test(arguments: [AndroidRelease.android15, .android16])
    func safeListMatchesJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            let info = info(release)
            var contents = Parcel()
            contents.append(Int32(1)); contents.append(Int32(1)); try info.write(to: &contents)
            var expected = Parcel()
            expected.append(Int32(contents.bytes.count))
            expected.append(Int32(0))  // in place
            expected.appendRaw(contents.bytes)

            for (list, bytes) in [
                (InputMethodInfoSafeList([info]), expected.bytes), (InputMethodInfoSafeList(), [0xFF, 0xFF, 0xFF, 0xFF]),
            ] {
                var parcel = Parcel()
                try list.write(to: &parcel)
                #expect(parcel.bytes == bytes)
                var reader = parcel.reader()
                #expect(try InputMethodInfoSafeList(from: &reader) == list)
                #expect(reader.isAtEnd)
            }
        }
    }
}
