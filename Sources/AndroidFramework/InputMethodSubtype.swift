import Binder

/// `android.view.inputmethod.InputMethodSubtype`: one mode of an input
/// method, such as a language and keyboard layout.
///
/// Matches `InputMethodSubtype.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Adds |
/// |---|---|
/// | 11 | name resource, icon resource, locale, language tag, mode, extra value (`String16`s), auxiliary, overrides implicitly enabled, hash code, subtype ID, ASCII capable |
/// | 14 | after the name resource: the name override as a `CharSequence`, then the physical keyboard language tag and layout type as `String8`s |
/// | 16 | after the name override: the layout label resource and non-localized layout label |
///
/// Java reads a missing string as empty, so the strings here are not
/// optional. Styled text in a name override or layout label cannot be read.
public struct InputMethodSubtype: BinderParcelable, Hashable, Sendable {

    public var nameResId: Int32

    /// Shown instead of the name resource. Android 14 added it.
    public var nameOverride: String

    /// Android 16 added it.
    public var layoutLabelResId: Int32

    /// Android 16 added it.
    public var layoutLabelNonLocalized: String

    /// The physical keyboard's language tag. Android 14 added it.
    public var physicalKeyboardLanguageTag: String

    /// The physical keyboard's layout type, such as `qwerty`. Android 14
    /// added it.
    public var physicalKeyboardLayoutType: String

    public var iconResId: Int32

    /// The legacy locale string, such as `en_US`.
    public var locale: String

    /// The BCP 47 language tag, such as `en-US`.
    public var languageTag: String

    /// Such as `keyboard` or `voice`.
    public var mode: String

    public var extraValue: String

    public var isAuxiliary: Bool

    public var overridesImplicitlyEnabledSubtype: Bool

    /// Java's `hashCode()`, computed from the fields when the subtype is
    /// built and sent as is.
    public var hashCode: Int32

    /// The stable ID, `0` for none.
    public var subtypeId: Int32

    public var isAsciiCapable: Bool

    public init(
        nameResId: Int32 = 0, nameOverride: String = "", layoutLabelResId: Int32 = 0,
        layoutLabelNonLocalized: String = "", physicalKeyboardLanguageTag: String = "",
        physicalKeyboardLayoutType: String = "", iconResId: Int32 = 0, locale: String = "",
        languageTag: String = "", mode: String = "", extraValue: String = "", isAuxiliary: Bool = false,
        overridesImplicitlyEnabledSubtype: Bool = false, hashCode: Int32 = 0, subtypeId: Int32 = 0,
        isAsciiCapable: Bool = false
    ) {
        self.nameResId = nameResId
        self.nameOverride = nameOverride
        self.layoutLabelResId = layoutLabelResId
        self.layoutLabelNonLocalized = layoutLabelNonLocalized
        self.physicalKeyboardLanguageTag = physicalKeyboardLanguageTag
        self.physicalKeyboardLayoutType = physicalKeyboardLayoutType
        self.iconResId = iconResId
        self.locale = locale
        self.languageTag = languageTag
        self.mode = mode
        self.extraValue = extraValue
        self.isAuxiliary = isAuxiliary
        self.overridesImplicitlyEnabledSubtype = overridesImplicitlyEnabledSubtype
        self.hashCode = hashCode
        self.subtypeId = subtypeId
        self.isAsciiCapable = isAsciiCapable
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        nameResId = try reader.readInt32()
        if release >= .android14 {
            nameOverride = try reader.readCharSequence() ?? ""
            if release >= .android16 {
                layoutLabelResId = try reader.readInt32()
                layoutLabelNonLocalized = try reader.readCharSequence() ?? ""
            }
            physicalKeyboardLanguageTag = try reader.readString8() ?? ""
            physicalKeyboardLayoutType = try reader.readString8() ?? ""
        }
        iconResId = try reader.readInt32()
        locale = try reader.readString() ?? ""
        languageTag = try reader.readString() ?? ""
        mode = try reader.readString() ?? ""
        extraValue = try reader.readString() ?? ""
        isAuxiliary = try reader.readInt32() == 1
        overridesImplicitlyEnabledSubtype = try reader.readInt32() == 1
        hashCode = try reader.readInt32()
        subtypeId = try reader.readInt32()
        isAsciiCapable = try reader.readInt32() == 1
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(nameResId)
        if release >= .android14 {
            parcel.appendCharSequence(nameOverride)
            if release >= .android16 {
                parcel.append(layoutLabelResId)
                parcel.appendCharSequence(layoutLabelNonLocalized)
            }
            parcel.appendString8(physicalKeyboardLanguageTag)
            parcel.appendString8(physicalKeyboardLayoutType)
        }
        parcel.append(iconResId)
        parcel.append(locale)
        parcel.append(languageTag)
        parcel.append(mode)
        parcel.append(extraValue)
        parcel.append(Int32(isAuxiliary ? 1 : 0))
        parcel.append(Int32(overridesImplicitlyEnabledSubtype ? 1 : 0))
        parcel.append(hashCode)
        parcel.append(subtypeId)
        parcel.append(Int32(isAsciiCapable ? 1 : 0))
    }
}
