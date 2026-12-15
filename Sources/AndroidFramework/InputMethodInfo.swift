import Binder

/// `android.view.inputmethod.InputMethodInfo`: an installed input method,
/// such as an on-screen keyboard.
///
/// Matches `InputMethodInfo.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Adds |
/// |---|---|
/// | 12 | spell checker and picker flags, handled configuration changes |
/// | 13 | touch exploration and stylus handwriting flags |
/// | 14 | stylus handwriting settings activity |
/// | 15 | language settings activity, virtual device and connectionless handwriting flags |
public struct InputMethodInfo: BinderParcelable, Equatable, Sendable {

    /// The service's flattened component name, which identifies the input
    /// method.
    public var id: String?
    public var settingsActivityName: String?

    /// Android 15 added it.
    public var languageSettingsActivityName: String?

    /// The boolean resource saying whether the input method is a default one.
    public var isDefaultResId: Int32 = 0
    public var isAuxiliary = false
    public var supportsSwitchingToNextInputMethod = false
    public var inlineSuggestionsEnabled = false

    /// Android 13 added it.
    public var supportsInlineSuggestionsWithTouchExploration = false

    /// Android 12 added it.
    public var suppressesSpellChecker = false

    /// Android 12 added it.
    public var showInInputMethodPicker = true
    public var isVrOnly = false

    /// Android 15 added it.
    public var isVirtualDeviceOnly = false

    /// The service that implements the input method.
    public var service = ResolveInfo()

    /// The input method's modes, such as languages, still compressed.
    public var subtypes = InputMethodSubtypeArray()

    /// The configuration changes the input method handles itself, as
    /// `ActivityInfo.CONFIG_*` flags. Android 12 added it.
    public var handledConfigChanges: Int32 = 0

    /// Android 13 added it.
    public var supportsStylusHandwriting = false

    /// Android 15 added it.
    public var supportsConnectionlessStylusHandwriting = false

    /// Android 14 added it.
    public var stylusHandwritingSettingsActivity: String?

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readString()
        settingsActivityName = try reader.readString()
        if AndroidRelease.current >= .android15 { languageSettingsActivityName = try reader.readString8() }
        isDefaultResId = try reader.readInt32()
        isAuxiliary = try reader.readInt32() == 1
        supportsSwitchingToNextInputMethod = try reader.readInt32() == 1
        inlineSuggestionsEnabled = try reader.readInt32() == 1
        if AndroidRelease.current >= .android13 {
            supportsInlineSuggestionsWithTouchExploration = try reader.readInt32() == 1
        }
        if AndroidRelease.current >= .android12 {
            suppressesSpellChecker = try reader.readBool()
            showInInputMethodPicker = try reader.readBool()
        }
        isVrOnly = try reader.readBool()
        if AndroidRelease.current >= .android15 { isVirtualDeviceOnly = try reader.readBool() }
        service = try ResolveInfo(from: &reader)
        subtypes = try InputMethodSubtypeArray(from: &reader)
        if AndroidRelease.current >= .android12 { handledConfigChanges = try reader.readInt32() }
        if AndroidRelease.current >= .android13 { supportsStylusHandwriting = try reader.readBool() }
        if AndroidRelease.current >= .android15 { supportsConnectionlessStylusHandwriting = try reader.readBool() }
        if AndroidRelease.current >= .android14 { stylusHandwritingSettingsActivity = try reader.readString8() }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(id)
        parcel.appendOptionalString(settingsActivityName)
        if AndroidRelease.current >= .android15 { parcel.appendString8(languageSettingsActivityName) }
        parcel.append(isDefaultResId)
        parcel.append(Int32(isAuxiliary ? 1 : 0))
        parcel.append(Int32(supportsSwitchingToNextInputMethod ? 1 : 0))
        parcel.append(Int32(inlineSuggestionsEnabled ? 1 : 0))
        if AndroidRelease.current >= .android13 {
            parcel.append(Int32(supportsInlineSuggestionsWithTouchExploration ? 1 : 0))
        }
        if AndroidRelease.current >= .android12 {
            parcel.append(suppressesSpellChecker)
            parcel.append(showInInputMethodPicker)
        }
        parcel.append(isVrOnly)
        if AndroidRelease.current >= .android15 { parcel.append(isVirtualDeviceOnly) }
        try service.write(to: &parcel)
        try subtypes.write(to: &parcel)
        if AndroidRelease.current >= .android12 { parcel.append(handledConfigChanges) }
        if AndroidRelease.current >= .android13 { parcel.append(supportsStylusHandwriting) }
        if AndroidRelease.current >= .android15 { parcel.append(supportsConnectionlessStylusHandwriting) }
        if AndroidRelease.current >= .android14 { parcel.appendString8(stylusHandwritingSettingsActivity) }
    }
}
