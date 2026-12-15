import Binder
import Testing
@testable import AndroidFramework

/// `CursorAnchorInfo` and `WifiScanner.ScanSettings` against their Java
/// `writeToParcel` layouts.
@Suite struct CursorAnchorScanSettingsTests {

    private static func check<T: BinderParcelable & Equatable>(
        _ value: T, on release: AndroidRelease, expected: (inout Parcel) throws -> Void
    ) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in
            var expectedParcel = Parcel()
            try expected(&expectedParcel)
            var parcel = Parcel()
            try value.write(to: &parcel)
            #expect(parcel.bytes == expectedParcel.bytes, "\(T.self) on \(release)")
            var reader = parcel.reader()
            #expect(try T(from: &reader) == value, "\(T.self) on \(release)")
            #expect(reader.isAtEnd)
        }
    }

    @Test func cursorAnchorInfoAcrossReleases() throws {
        let bounds = SparseRectFArray(keys: [0, 1], coordinates: [0, 0, 10, 20, 10, 0, 20, 20], flags: [1, 1])
        var info = CursorAnchorInfo(
            hashCode: 12_345, selectionStart: 2, selectionEnd: 2, composingTextStart: 0, composingText: "hi",
            insertionMarkerFlags: 1, insertionMarkerHorizontal: 20, insertionMarkerTop: 0,
            insertionMarkerBaseline: 16, insertionMarkerBottom: 20, characterBounds: bounds,
            matrixValues: [1, 0, 0, 0, 1, 0, 0, 0, 1]
        )
        func head(_ parcel: inout Parcel) throws {
            for value: Int32 in [12_345, 2, 2, 0] { parcel.append(value) }
            try parcel.appendCharSequence("hi"); parcel.append(Int32(1))
            for value: Float in [20, 0, 16, 20] { parcel.appendFloat(value) }
        }
        func boundsBody(_ parcel: inout Parcel) {
            parcel.appendInt32Array([0, 1]); parcel.appendFloatArray([0, 0, 10, 20, 10, 0, 20, 20])
            parcel.appendInt32Array([1, 1])
        }
        let matrix: [Float] = [1, 0, 0, 0, 1, 0, 0, 0, 1]
        try Self.check(info, on: .android12) {
            try head(&$0); $0.append("android.view.inputmethod.SparseRectFArray"); boundsBody(&$0)
            $0.appendFloatArray(matrix)
        }
        let editor = RectF(left: 0, top: 0, right: 100, bottom: 40)
        info.editorBoundsInfo = EditorBoundsInfo(hashCode: 7, editorBounds: editor)
        try Self.check(info, on: .android13) {
            try head(&$0); $0.append("android.view.inputmethod.SparseRectFArray"); boundsBody(&$0)
            $0.append(Int32(1)); $0.append(Int32(7)); $0.append(Int32(1)); try editor.write(to: &$0); $0.append(Int32(0))
            $0.appendFloatArray(matrix)
        }
        let appearance = TextAppearanceInfo(
            textSize: 42, textLocales: LocaleList("en-US"), systemFontFamilyName: "sans-serif", textFontWeight: 400,
            fontFeatureSettings: "smcp", textColor: -16_777_216
        )
        info.visibleLineBounds = [0, 0, 100, 20]
        info.textAppearanceInfo = appearance
        try Self.check(info, on: .android14) {
            try head(&$0); $0.append(Int32(1)); boundsBody(&$0)
            $0.append(Int32(1)); $0.append(Int32(7)); $0.append(Int32(1)); try editor.write(to: &$0); $0.append(Int32(0))
            $0.appendFloatArray(matrix); $0.appendFloatArray([0, 0, 100, 20])
            $0.append(Int32(1)); $0.appendFloat(42); try LocaleList("en-US").write(to: &$0); $0.append(false)
            $0.appendString8("sans-serif"); $0.append(Int32(400)); $0.append(Int32(0))
            for value: Float in [0, 0, 0] { $0.appendFloat(value) }
            $0.append(Int32(0)); $0.append(false); $0.append(false); $0.appendFloat(0)
            $0.appendString8("smcp"); $0.appendString8(nil); $0.append(Int32(0)); $0.append(Int32(0)); $0.appendFloat(1)
            for value: Int32 in [0, -16_777_216, 0, 0] { $0.append(value) }
        }
    }

    @Test func scanSettingsAcrossReleases() throws {
        var settings = WifiScanner.ScanSettings(
            periodInMs: 10_000, reportEvents: 1, numBssidsPerScan: 8, type: 2, hideFromAppOps: true,
            channels: [.init(frequency: 2_412, dwellTimeMs: 50), .init(frequency: 5_180, isPassive: true)],
            hiddenNetworks: ["\"Hidden\""]
        )
        func head(_ parcel: inout Parcel) {
            for value: Int32 in [0, 10_000, 1, 8, 0, 0, 0, 0, 2, 0, 1] { parcel.append(value) }
        }
        func tail(_ parcel: inout Parcel) {
            for value: Int32 in [2, 2_412, 50, 0, 5_180, 0, 1, 1] { parcel.append(value) }
            parcel.append("\"Hidden\"")
        }
        try Self.check(settings, on: .android11) { head(&$0); tail(&$0) }
        settings.rnrSetting = 1
        settings.enable6GhzPsc = true
        try Self.check(settings, on: .android13) { head(&$0); $0.append(Int32(1)); $0.append(true); tail(&$0) }
        settings.vendorIes = [WifiScanResult.InformationElement(id: 221, bytes: [0x00, 0x50, 0xF2])]
        try Self.check(settings, on: .android14) {
            head(&$0); $0.append(Int32(1)); $0.append(true); tail(&$0)
            $0.append(Int32(1)); $0.append(Int32(1)); $0.append(Int32(221)); $0.append(Int32(0))
            $0.append(bytes: [0x00, 0x50, 0xF2])
        }
    }
}
