import Binder

/// `android.content.res.Configuration`: the device configuration resources
/// are chosen for, such as the locales, screen size and night mode.
///
/// Matches `Configuration.writeToParcel` for ``AndroidRelease/current``:
///
/// | Release | Change |
/// |---|---|
/// | 11 | the locales and the window configuration are written by Java class name |
/// | 12 | both are written directly; ``fontWeightAdjustment`` added at the end |
/// | 14 | ``grammaticalGender`` added at the end |
///
/// The defaults are those of Java's `setToDefaults`.
public struct Configuration: BinderParcelable, Equatable, Sendable {

    public var fontScale: Float = 1
    public var mcc: Int32 = 0
    public var mnc: Int32 = 0
    public var locales: LocaleList? = LocaleList("")
    public var userSetLocale = false
    public var touchscreen: Int32 = 0
    public var keyboard: Int32 = 0
    public var keyboardHidden: Int32 = 0
    public var hardKeyboardHidden: Int32 = 0
    public var navigation: Int32 = 0
    public var navigationHidden: Int32 = 0
    public var orientation: Int32 = 0
    public var screenLayout: Int32 = 0
    public var colorMode: Int32 = 0
    public var uiMode: Int32 = 0
    public var screenWidthDp: Int32 = 0
    public var screenHeightDp: Int32 = 0
    public var smallestScreenWidthDp: Int32 = 0
    public var densityDpi: Int32 = 0
    public var compatScreenWidthDp: Int32 = 0
    public var compatScreenHeightDp: Int32 = 0
    public var compatSmallestScreenWidthDp: Int32 = 0
    public var windowConfiguration = WindowConfiguration()
    public var assetsSeq: Int32 = 0
    public var seq: Int32 = 0

    /// Android 12 and later; `Int32.max` when undefined.
    public var fontWeightAdjustment: Int32 = .max

    /// Android 14 and later; `-1` when undefined.
    public var grammaticalGender: Int32 = -1

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        fontScale = try reader.readFloat()
        mcc = try reader.readInt32()
        mnc = try reader.readInt32()
        locales = release >= .android12
            ? try reader.readPresent(LocaleList.self) : try reader.readParcelable(LocaleList.self)
        userSetLocale = try reader.readInt32() == 1
        touchscreen = try reader.readInt32()
        keyboard = try reader.readInt32()
        keyboardHidden = try reader.readInt32()
        hardKeyboardHidden = try reader.readInt32()
        navigation = try reader.readInt32()
        navigationHidden = try reader.readInt32()
        orientation = try reader.readInt32()
        screenLayout = try reader.readInt32()
        colorMode = try reader.readInt32()
        uiMode = try reader.readInt32()
        screenWidthDp = try reader.readInt32()
        screenHeightDp = try reader.readInt32()
        smallestScreenWidthDp = try reader.readInt32()
        densityDpi = try reader.readInt32()
        compatScreenWidthDp = try reader.readInt32()
        compatScreenHeightDp = try reader.readInt32()
        compatSmallestScreenWidthDp = try reader.readInt32()
        if release >= .android12 {
            windowConfiguration = try WindowConfiguration(from: &reader)
        } else {
            // `writeValue`: `VAL_PARCELABLE`, then the parcelable by class name.
            let type = try reader.readInt32()
            guard type == Self.parcelableValue, let value = try reader.readParcelable(WindowConfiguration.self) else {
                throw ParcelError.invalidLength(type)
            }
            windowConfiguration = value
        }
        assetsSeq = try reader.readInt32()
        seq = try reader.readInt32()
        if release >= .android12 { fontWeightAdjustment = try reader.readInt32() }
        if release >= .android14 { grammaticalGender = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendFloat(fontScale)
        parcel.append(mcc)
        parcel.append(mnc)
        if release >= .android12 { try parcel.appendPresent(locales) } else { try parcel.appendParcelable(locales) }
        parcel.append(userSetLocale)
        parcel.append(touchscreen)
        parcel.append(keyboard)
        parcel.append(keyboardHidden)
        parcel.append(hardKeyboardHidden)
        parcel.append(navigation)
        parcel.append(navigationHidden)
        parcel.append(orientation)
        parcel.append(screenLayout)
        parcel.append(colorMode)
        parcel.append(uiMode)
        parcel.append(screenWidthDp)
        parcel.append(screenHeightDp)
        parcel.append(smallestScreenWidthDp)
        parcel.append(densityDpi)
        parcel.append(compatScreenWidthDp)
        parcel.append(compatScreenHeightDp)
        parcel.append(compatSmallestScreenWidthDp)
        if release >= .android12 {
            try windowConfiguration.write(to: &parcel)
        } else {
            parcel.append(Self.parcelableValue)
            try parcel.appendParcelable(windowConfiguration)
        }
        parcel.append(assetsSeq)
        parcel.append(seq)
        if release >= .android12 { parcel.append(fontWeightAdjustment) }
        if release >= .android14 { parcel.append(grammaticalGender) }
    }

    /// `Parcel.VAL_PARCELABLE`.
    private static let parcelableValue: Int32 = 4
}

/// `android.app.WindowConfiguration`: the bounds and windowing mode of a
/// window container.
///
/// Matches `WindowConfiguration.writeToParcel` for ``AndroidRelease/current``:
///
/// | Release | Change |
/// |---|---|
/// | 11 | the bounds by Java class name; no ``maxBounds`` |
/// | 12 | the bounds written directly; ``maxBounds`` added after ``appBounds`` |
/// | 13 | ``displayRotation`` added at the end |
/// | 15 | ``displayWindowingMode`` removed |
public struct WindowConfiguration: BinderParcelable, Hashable, Sendable {

    public var bounds = Rect()
    public var appBounds: Rect?

    /// Android 12 and later.
    public var maxBounds = Rect()

    /// `WINDOWING_MODE_*`.
    public var windowingMode: Int32 = 0

    /// `ACTIVITY_TYPE_*`.
    public var activityType: Int32 = 0

    public var alwaysOnTop: Int32 = 0

    /// `Surface.ROTATION_*`, or `-1` when undefined.
    public var rotation: Int32 = -1

    /// Android 11 through 14.
    public var displayWindowingMode: Int32 = 0

    /// Android 13 and later; `-1` when undefined.
    public var displayRotation: Int32 = -1

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        if release >= .android12 {
            bounds = try Rect(from: &reader)
            appBounds = try reader.readPresent(Rect.self)
            maxBounds = try Rect(from: &reader)
        } else {
            bounds = try reader.readParcelable(Rect.self) ?? Rect()
            appBounds = try reader.readParcelable(Rect.self)
        }
        windowingMode = try reader.readInt32()
        activityType = try reader.readInt32()
        alwaysOnTop = try reader.readInt32()
        rotation = try reader.readInt32()
        if release < .android15 { displayWindowingMode = try reader.readInt32() }
        if release >= .android13 { displayRotation = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        if release >= .android12 {
            try bounds.write(to: &parcel)
            try parcel.appendPresent(appBounds)
            try maxBounds.write(to: &parcel)
        } else {
            try parcel.appendParcelable(bounds)
            try parcel.appendParcelable(appBounds)
        }
        parcel.append(windowingMode)
        parcel.append(activityType)
        parcel.append(alwaysOnTop)
        parcel.append(rotation)
        if release < .android15 { parcel.append(displayWindowingMode) }
        if release >= .android13 { parcel.append(displayRotation) }
    }
}

/// `android.os.LocaleList`: an ordered list of locales.
///
/// Matches `LocaleList.writeToParcel`: the comma-separated language tags as a
/// `String8`.
public struct LocaleList: BinderParcelable, Hashable, Sendable {

    /// The language tags joined with commas, such as `"en-US,fr-FR"`.
    public var languageTags: String

    public init(_ languageTags: String) {
        self.languageTags = languageTags
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let tags = try reader.readString8() else { throw ParcelError.invalidLength(-1) }
        languageTags = tags
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(languageTags)
    }
}
