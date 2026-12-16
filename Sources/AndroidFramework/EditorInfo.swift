import Binder

/// `android.view.inputmethod.EditorInfo`: describes a text field to the input
/// method.
///
/// Matches `EditorInfo.writeToParcel` for ``AndroidRelease/current``:
///
/// | Release | Change |
/// |---|---|
/// | 11 | the surrounding text always, without its offset |
/// | 12 | ``internalImeOptions`` added; the surrounding text only if there is some, and with its offset |
/// | 14 | ``initialToolType`` and the handwriting gestures added |
/// | 15 | ``isStylusHandwritingEnabled`` added |
/// | 16 | ``isWritingToolsEnabled`` added |
///
/// Android 15 and 16 write ``isStylusHandwritingEnabled`` behind a feature
/// flag, which their release configurations turn on and make read-only.
public struct EditorInfo: BinderParcelable, Equatable, Sendable {

    /// `InputType.*`.
    public var inputType: Int32 = 0

    /// `IME_FLAG_*` and an `IME_ACTION_*`.
    public var imeOptions: Int32 = 0

    /// Options that only some input method understands.
    public var privateImeOptions: String?

    /// `IME_INTERNAL_FLAG_*`. Android 12 and later.
    public var internalImeOptions: Int32 = 0

    /// What to call the action key, in place of the one in ``imeOptions``.
    public var actionLabel: CharSequence?

    /// Sent back when the user presses a key with ``actionLabel``.
    public var actionId: Int32 = 0

    /// Where the selection was when editing started, or `-1` if unknown.
    public var initialSelectionStart: Int32 = -1
    public var initialSelectionEnd: Int32 = -1

    /// `TextUtils.CAP_MODE_*` at the start of the selection.
    public var initialCapsMode: Int32 = 0

    /// `MotionEvent.TOOL_TYPE_*` that editing was started with. Android 14 and
    /// later.
    public var initialToolType: Int32 = 0

    public var hintText: CharSequence?
    public var label: CharSequence?

    /// The app the field is in.
    public var packageName: String?

    public var autofillId: AutofillId?

    /// The field's view ID, and any name the app gives it.
    public var fieldId: Int32 = 0
    public var fieldName: String?

    public var extras: Bundle?

    /// `HandwritingGesture.GESTURE_TYPE_*` the editor can perform, and the
    /// ones it can preview. Android 14 and later.
    public var supportedHandwritingGestureTypes: Int32 = 0
    public var supportedHandwritingGesturePreviewTypes: Int32 = 0

    /// Android 15 and later.
    public var isStylusHandwritingEnabled = false

    /// The text when editing started. Android 11 does not send its offset.
    public var initialSurroundingText: SurroundingText?

    /// The languages to type in, if the app prefers some. An empty list is
    /// read as none, as Java does.
    public var hintLocales: LocaleList?

    /// The MIME types of content that can be inserted.
    public var contentMimeTypes: [String?]?

    /// The user whose input method to use, if not the app's own.
    public var targetInputMethodUser: UserHandle?

    /// Android 16 and later.
    public var isWritingToolsEnabled = true

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        inputType = try reader.readInt32()
        imeOptions = try reader.readInt32()
        privateImeOptions = try reader.readString()
        if release >= .android12 { internalImeOptions = try reader.readInt32() }
        actionLabel = try reader.readCharSequence()
        actionId = try reader.readInt32()
        initialSelectionStart = try reader.readInt32()
        initialSelectionEnd = try reader.readInt32()
        initialCapsMode = try reader.readInt32()
        if release >= .android14 { initialToolType = try reader.readInt32() }
        hintText = try reader.readCharSequence()
        label = try reader.readCharSequence()
        packageName = try reader.readString()
        autofillId = try reader.readParcelable(AutofillId.self)
        fieldId = try reader.readInt32()
        fieldName = try reader.readString()
        extras = try reader.readBundle()
        if release >= .android14 {
            supportedHandwritingGestureTypes = try reader.readInt32()
            supportedHandwritingGesturePreviewTypes = try reader.readInt32()
        }
        if release >= .android15 { isStylusHandwritingEnabled = try reader.readBool() }
        initialSurroundingText = try Self.readSurroundingText(from: &reader)
        let locales = try LocaleList(from: &reader)
        hintLocales = locales.languageTags.isEmpty ? nil : locales
        contentMimeTypes = try reader.readStringArray()
        let user = try UserHandle(from: &reader)
        targetInputMethodUser = user.identifier == Self.nullUser ? nil : user
        if release >= .android16 { isWritingToolsEnabled = try reader.readBool() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(inputType)
        parcel.append(imeOptions)
        parcel.appendOptionalString(privateImeOptions)
        if release >= .android12 { parcel.append(internalImeOptions) }
        try parcel.appendCharSequence(actionLabel)
        parcel.append(actionId)
        parcel.append(initialSelectionStart)
        parcel.append(initialSelectionEnd)
        parcel.append(initialCapsMode)
        if release >= .android14 { parcel.append(initialToolType) }
        try parcel.appendCharSequence(hintText)
        try parcel.appendCharSequence(label)
        parcel.appendOptionalString(packageName)
        try parcel.appendParcelable(autofillId)
        parcel.append(fieldId)
        parcel.appendOptionalString(fieldName)
        try parcel.appendBundle(extras)
        if release >= .android14 {
            parcel.append(supportedHandwritingGestureTypes)
            parcel.append(supportedHandwritingGesturePreviewTypes)
        }
        if release >= .android15 { parcel.append(isStylusHandwritingEnabled) }
        try writeSurroundingText(to: &parcel)
        try (hintLocales ?? LocaleList("")).write(to: &parcel)
        parcel.appendStringArray(contentMimeTypes)
        parcel.append(targetInputMethodUser?.identifier ?? Self.nullUser)
        if release >= .android16 { parcel.append(isWritingToolsEnabled) }
    }

    private static func readSurroundingText(from reader: inout Parcel.Reader) throws -> SurroundingText? {
        guard AndroidRelease.current < .android12 else {
            return try reader.readBool() ? try SurroundingText(from: &reader) : nil
        }
        let text = try reader.readCharSequence()
        let start = try reader.readInt32(), end = try reader.readInt32()
        return text.map { SurroundingText($0, selectionStart: start, selectionEnd: end) }
    }

    private func writeSurroundingText(to parcel: inout Parcel) throws {
        guard AndroidRelease.current < .android12 else {
            parcel.append(initialSurroundingText != nil)
            try initialSurroundingText?.write(to: &parcel)
            return
        }
        try parcel.appendCharSequence(initialSurroundingText?.text)
        parcel.append(initialSurroundingText?.selectionStart ?? 0)
        parcel.append(initialSurroundingText?.selectionEnd ?? 0)
    }

    /// `UserHandle.USER_NULL`.
    private static let nullUser: Int32 = -10000
}
