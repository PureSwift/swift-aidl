import Binder

/// `android.view.inputmethod.CursorAnchorInfo`: where the cursor, the
/// composing text and its characters are on screen, for an input method.
///
/// Matches `CursorAnchorInfo.writeToParcel` for ``AndroidRelease/current``:
/// the hash code, selection start and end and composing text start as
/// `int32`s, the composing text as a `CharSequence` (plain text only), the
/// insertion marker flags as an `int32` and its horizontal, top, baseline
/// and bottom as `float`s, the character bounds (with `writeParcelable`
/// before Android 14, `writeTypedObject` from Android 14), from Android 13
/// the editor bounds with `writeTypedObject`, the matrix values with
/// `writeFloatArray`, then, from Android 14, the visible line bounds with
/// `writeFloatArray` and the text appearance with `writeTypedObject`.
public struct CursorAnchorInfo: BinderParcelable, Hashable, Sendable {

    /// The hash code Java computes from the other fields when it builds
    /// one. It is written as given and not checked when read.
    public var hashCode: Int32
    public var selectionStart: Int32
    public var selectionEnd: Int32
    public var composingTextStart: Int32
    public var composingText: String?

    /// `FLAG_HAS_VISIBLE_REGION` (`1`), `FLAG_HAS_INVISIBLE_REGION` (`2`)
    /// and `FLAG_IS_RTL` (`4`).
    public var insertionMarkerFlags: Int32
    public var insertionMarkerHorizontal: Float
    public var insertionMarkerTop: Float
    public var insertionMarkerBaseline: Float
    public var insertionMarkerBottom: Float
    public var characterBounds: SparseRectFArray?

    /// Not written before Android 13.
    public var editorBoundsInfo: EditorBoundsInfo?

    /// The nine values of the matrix from local to screen coordinates.
    public var matrixValues: [Float]?

    /// Left, top, right and bottom of each visible line. Not written before
    /// Android 14.
    public var visibleLineBounds: [Float]?

    /// Not written before Android 14.
    public var textAppearanceInfo: TextAppearanceInfo?

    public init(
        hashCode: Int32 = 0, selectionStart: Int32 = -1, selectionEnd: Int32 = -1, composingTextStart: Int32 = -1,
        composingText: String? = nil, insertionMarkerFlags: Int32 = 0, insertionMarkerHorizontal: Float = .nan,
        insertionMarkerTop: Float = .nan, insertionMarkerBaseline: Float = .nan,
        insertionMarkerBottom: Float = .nan, characterBounds: SparseRectFArray? = nil,
        editorBoundsInfo: EditorBoundsInfo? = nil, matrixValues: [Float]? = nil, visibleLineBounds: [Float]? = nil,
        textAppearanceInfo: TextAppearanceInfo? = nil
    ) {
        self.hashCode = hashCode
        self.selectionStart = selectionStart
        self.selectionEnd = selectionEnd
        self.composingTextStart = composingTextStart
        self.composingText = composingText
        self.insertionMarkerFlags = insertionMarkerFlags
        self.insertionMarkerHorizontal = insertionMarkerHorizontal
        self.insertionMarkerTop = insertionMarkerTop
        self.insertionMarkerBaseline = insertionMarkerBaseline
        self.insertionMarkerBottom = insertionMarkerBottom
        self.characterBounds = characterBounds
        self.editorBoundsInfo = editorBoundsInfo
        self.matrixValues = matrixValues
        self.visibleLineBounds = visibleLineBounds
        self.textAppearanceInfo = textAppearanceInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(
            hashCode: try reader.readInt32(), selectionStart: try reader.readInt32(),
            selectionEnd: try reader.readInt32(), composingTextStart: try reader.readInt32(),
            composingText: try reader.readCharSequence(), insertionMarkerFlags: try reader.readInt32(),
            insertionMarkerHorizontal: try reader.readFloat(), insertionMarkerTop: try reader.readFloat(),
            insertionMarkerBaseline: try reader.readFloat(), insertionMarkerBottom: try reader.readFloat()
        )
        characterBounds =
            release >= .android14
            ? try reader.readPresent(SparseRectFArray.self) : try reader.readParcelable(SparseRectFArray.self)
        if release >= .android13 { editorBoundsInfo = try reader.readPresent(EditorBoundsInfo.self) }
        matrixValues = try reader.readFloatArray()
        if release >= .android14 {
            visibleLineBounds = try reader.readFloatArray()
            textAppearanceInfo = try reader.readPresent(TextAppearanceInfo.self)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        for value in [hashCode, selectionStart, selectionEnd, composingTextStart] { parcel.append(value) }
        parcel.appendCharSequence(composingText)
        parcel.append(insertionMarkerFlags)
        for value in [insertionMarkerHorizontal, insertionMarkerTop, insertionMarkerBaseline, insertionMarkerBottom] {
            parcel.appendFloat(value)
        }
        if release >= .android14 {
            try parcel.appendPresent(characterBounds)
        } else {
            try parcel.appendParcelable(characterBounds)
        }
        if release >= .android13 { try parcel.appendPresent(editorBoundsInfo) }
        parcel.appendFloatArray(matrixValues)
        if release >= .android14 {
            parcel.appendFloatArray(visibleLineBounds)
            try parcel.appendPresent(textAppearanceInfo)
        }
    }
}

/// `android.view.inputmethod.SparseRectFArray`: the bounds of characters,
/// by index.
///
/// Matches `SparseRectFArray.writeToParcel`, unchanged from Android 11
/// through 16: the keys with `writeIntArray`, the coordinates with
/// `writeFloatArray`, then the flags with `writeIntArray`.
public struct SparseRectFArray: BinderParcelable, Hashable, Sendable {

    /// The character indices, ascending.
    public var keys: [Int32]?

    /// Left, top, right and bottom for each key.
    public var coordinates: [Float]?

    /// `CursorAnchorInfo.FLAG_*` for each key.
    public var flags: [Int32]?

    public init(keys: [Int32]?, coordinates: [Float]?, flags: [Int32]?) {
        self.keys = keys
        self.coordinates = coordinates
        self.flags = flags
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(keys: try reader.readInt32Array(), coordinates: try reader.readFloatArray(), flags: try reader.readInt32Array())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendInt32Array(keys)
        parcel.appendFloatArray(coordinates)
        parcel.appendInt32Array(flags)
    }
}

/// `android.view.inputmethod.EditorBoundsInfo`: the bounds of an editor and
/// the area that accepts handwriting. Added in Android 13.
///
/// Matches `EditorBoundsInfo.writeToParcel`: the hash code as an `int32`,
/// then the editor and handwriting bounds, each a ``RectF`` with
/// `writeTypedObject`.
public struct EditorBoundsInfo: BinderParcelable, Hashable, Sendable {

    /// Written as given and not checked when read, as in
    /// ``CursorAnchorInfo``.
    public var hashCode: Int32
    public var editorBounds: RectF?
    public var handwritingBounds: RectF?

    public init(hashCode: Int32 = 0, editorBounds: RectF?, handwritingBounds: RectF? = nil) {
        self.hashCode = hashCode
        self.editorBounds = editorBounds
        self.handwritingBounds = handwritingBounds
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            hashCode: try reader.readInt32(), editorBounds: try reader.readPresent(RectF.self),
            handwritingBounds: try reader.readPresent(RectF.self)
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(hashCode)
        try parcel.appendPresent(editorBounds)
        try parcel.appendPresent(handwritingBounds)
    }
}

/// `android.view.inputmethod.TextAppearanceInfo`: how an editor's text
/// looks. Added in Android 14.
///
/// Matches `TextAppearanceInfo.writeToParcel`: the text size as a `float`,
/// the locales as a ``LocaleList`` inline, whether it is all caps, the
/// system font family as a `String8`, the font weight and style, the shadow
/// offset and radius as `float`s and its color, whether it uses elegant
/// text height and fallback line spacing, the letter spacing, the font
/// feature and variation settings as `String8`s, the line break style and
/// word style, the text scale, then the highlight, text, hint and link
/// colors. Flags and other numbers are `int32`s.
public struct TextAppearanceInfo: BinderParcelable, Hashable, Sendable {

    public var textSize: Float
    public var textLocales: LocaleList
    public var allCaps: Bool
    public var systemFontFamilyName: String?
    public var textFontWeight: Int32

    /// `Typeface.NORMAL` (`0`), `BOLD` (`1`), `ITALIC` (`2`) or
    /// `BOLD_ITALIC` (`3`).
    public var textStyle: Int32
    public var shadowDx: Float
    public var shadowDy: Float
    public var shadowRadius: Float
    public var shadowColor: Int32
    public var elegantTextHeight: Bool
    public var fallbackLineSpacing: Bool
    public var letterSpacing: Float
    public var fontFeatureSettings: String?
    public var fontVariationSettings: String?
    public var lineBreakStyle: Int32
    public var lineBreakWordStyle: Int32
    public var textScaleX: Float
    public var highlightTextColor: Int32
    public var textColor: Int32
    public var hintTextColor: Int32
    public var linkTextColor: Int32

    public init(
        textSize: Float, textLocales: LocaleList = LocaleList(""), allCaps: Bool = false,
        systemFontFamilyName: String? = nil, textFontWeight: Int32 = -1, textStyle: Int32 = 0, shadowDx: Float = 0,
        shadowDy: Float = 0, shadowRadius: Float = 0, shadowColor: Int32 = 0, elegantTextHeight: Bool = false,
        fallbackLineSpacing: Bool = false, letterSpacing: Float = 0, fontFeatureSettings: String? = nil,
        fontVariationSettings: String? = nil, lineBreakStyle: Int32 = 0, lineBreakWordStyle: Int32 = 0,
        textScaleX: Float = 1, highlightTextColor: Int32 = 0, textColor: Int32 = 0, hintTextColor: Int32 = 0,
        linkTextColor: Int32 = 0
    ) {
        self.textSize = textSize
        self.textLocales = textLocales
        self.allCaps = allCaps
        self.systemFontFamilyName = systemFontFamilyName
        self.textFontWeight = textFontWeight
        self.textStyle = textStyle
        self.shadowDx = shadowDx
        self.shadowDy = shadowDy
        self.shadowRadius = shadowRadius
        self.shadowColor = shadowColor
        self.elegantTextHeight = elegantTextHeight
        self.fallbackLineSpacing = fallbackLineSpacing
        self.letterSpacing = letterSpacing
        self.fontFeatureSettings = fontFeatureSettings
        self.fontVariationSettings = fontVariationSettings
        self.lineBreakStyle = lineBreakStyle
        self.lineBreakWordStyle = lineBreakWordStyle
        self.textScaleX = textScaleX
        self.highlightTextColor = highlightTextColor
        self.textColor = textColor
        self.hintTextColor = hintTextColor
        self.linkTextColor = linkTextColor
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(textSize: try reader.readFloat(), textLocales: try LocaleList(from: &reader))
        allCaps = try reader.readBool()
        systemFontFamilyName = try reader.readString8()
        textFontWeight = try reader.readInt32()
        textStyle = try reader.readInt32()
        shadowDx = try reader.readFloat()
        shadowDy = try reader.readFloat()
        shadowRadius = try reader.readFloat()
        shadowColor = try reader.readInt32()
        elegantTextHeight = try reader.readBool()
        fallbackLineSpacing = try reader.readBool()
        letterSpacing = try reader.readFloat()
        fontFeatureSettings = try reader.readString8()
        fontVariationSettings = try reader.readString8()
        lineBreakStyle = try reader.readInt32()
        lineBreakWordStyle = try reader.readInt32()
        textScaleX = try reader.readFloat()
        highlightTextColor = try reader.readInt32()
        textColor = try reader.readInt32()
        hintTextColor = try reader.readInt32()
        linkTextColor = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendFloat(textSize)
        try textLocales.write(to: &parcel)
        parcel.append(allCaps)
        parcel.appendString8(systemFontFamilyName)
        parcel.append(textFontWeight)
        parcel.append(textStyle)
        for value in [shadowDx, shadowDy, shadowRadius] { parcel.appendFloat(value) }
        parcel.append(shadowColor)
        parcel.append(elegantTextHeight)
        parcel.append(fallbackLineSpacing)
        parcel.appendFloat(letterSpacing)
        parcel.appendString8(fontFeatureSettings)
        parcel.appendString8(fontVariationSettings)
        parcel.append(lineBreakStyle)
        parcel.append(lineBreakWordStyle)
        parcel.appendFloat(textScaleX)
        for value in [highlightTextColor, textColor, hintTextColor, linkTextColor] { parcel.append(value) }
    }
}

extension Parcel {

    /// `writeFloatArray`: a count, then each `float`; `-1` for null.
    mutating func appendFloatArray(_ values: [Float]?) {
        guard let values else {
            append(Int32(-1))
            return
        }
        append(Int32(values.count))
        for value in values { appendFloat(value) }
    }
}

extension Parcel.Reader {

    /// `createFloatArray`.
    mutating func readFloatArray() throws -> [Float]? {
        try readArray { try $0.readFloat() }
    }
}
