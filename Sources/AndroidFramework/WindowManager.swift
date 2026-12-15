import Binder

/// `android.view.WindowManager`, as a namespace for its parcelable nested
/// type.
public enum WindowManager {

    /// `WindowManager.LayoutParams`: where a window goes and how it behaves.
    ///
    /// Matches `LayoutParams.writeToParcel` for ``AndroidRelease/current``:
    ///
    /// | Release | Change |
    /// |---|---|
    /// | 12 | the context token, refresh rate range, ``receivesInsetsIgnoringZOrder`` and ``blurBehindRadius`` added |
    /// | 12L | one size for the provided insets, and ``paramsForRotation``, added |
    /// | 13 | a size for each of the provided insets; ``insetsRoundedCornerFrame`` added |
    /// | 14 | ``providedInsets`` replaces the provided types and sizes; ``wallpaperTouchEventsEnabled`` and ``displayFlags`` added |
    /// | 15 | no ``insetsRoundedCornerFrame``; ``forciblyShownTypes``, ``desiredHdrHeadroom`` and the frame rate settings added |
    ///
    /// The defaults are those of Java's `LayoutParams()`.
    public struct LayoutParams: BinderParcelable, Hashable, Sendable {

        /// In pixels, or `-1` for `MATCH_PARENT` and `-2` for `WRAP_CONTENT`.
        public var width: Int32 = -1

        /// As ``width``.
        public var height: Int32 = -1

        /// How far the window is from where ``gravity`` puts it.
        public var x: Int32 = 0
        public var y: Int32 = 0

        /// `TYPE_*`, such as `2` for `TYPE_APPLICATION`.
        public var type: Int32 = 2

        /// `FLAG_*`.
        public var flags: Int32 = 0

        /// `PRIVATE_FLAG_*`.
        public var privateFlags: Int32 = 0

        /// `SOFT_INPUT_*`.
        public var softInputMode: Int32 = 0

        /// `LAYOUT_IN_DISPLAY_CUTOUT_MODE_*`.
        public var layoutInDisplayCutoutMode: Int32 = 0

        /// `Gravity.*`.
        public var gravity: Int32 = 0

        /// As a fraction of the container, as is ``verticalMargin``.
        public var horizontalMargin: Float = 0
        public var verticalMargin: Float = 0

        /// `PixelFormat.*`, such as `-1` for `OPAQUE`.
        public var format: Int32 = -1

        /// A style resource.
        public var windowAnimations: Int32 = 0

        public var alpha: Float = 1

        /// How much what is behind is dimmed, when `FLAG_DIM_BEHIND` is set.
        public var dimAmount: Float = 1

        /// From `0` to `1`, or `-1` for the user's setting.
        public var screenBrightness: Float = -1

        /// As ``screenBrightness``.
        public var buttonBrightness: Float = -1

        /// `ROTATION_ANIMATION_*`.
        public var rotationAnimation: Int32 = 0

        /// The activity or window token the window belongs to.
        public var token: BinderToken?

        /// The window context the window belongs to. Android 12 and later.
        public var windowContextToken: BinderToken?

        public var packageName: String?
        public var title: CharSequence?

        /// `ActivityInfo.SCREEN_ORIENTATION_*`.
        public var screenOrientation: Int32 = -1

        public var preferredRefreshRate: Float = 0
        public var preferredDisplayModeId: Int32 = 0

        /// Android 12 and later, as is ``preferredMaxDisplayRefreshRate``.
        public var preferredMinDisplayRefreshRate: Float = 0
        public var preferredMaxDisplayRefreshRate: Float = 0

        /// `View.SYSTEM_UI_FLAG_*`.
        public var systemUiVisibility: Int32 = 0

        /// As ``systemUiVisibility``, for the views in the window.
        public var subtreeSystemUiVisibility: Int32 = 0

        public var hasSystemUiListeners: Bool = false

        /// `INPUT_FEATURE_*`.
        public var inputFeatures: Int32 = 0

        /// In milliseconds, or `-1` for the user's setting.
        public var userActivityTimeout: Int64 = -1

        /// How much larger the surface is than the window, for its shadow.
        public var surfaceInsets: Rect = Rect()

        public var hasManualSurfaceInsets: Bool = false

        /// Android 12 and later.
        public var receivesInsetsIgnoringZOrder: Bool = false

        public var preservesPreviousSurfaceInsets: Bool = true

        /// The accessibility node the window is anchored to, or undefined.
        public var accessibilityIdOfAnchor: Int64 = 0x7FFF_FFFF_7FFF_FFFF

        public var accessibilityTitle: CharSequence?

        /// `ActivityInfo.COLOR_MODE_*`.
        public var colorMode: Int32 = 0

        /// When to hide the window, or `-1` for never.
        public var hideTimeoutMilliseconds: Int64 = -1

        /// `WindowInsetsController.APPEARANCE_*`.
        public var insetsAppearance: Int32 = 0

        /// `WindowInsetsController.BEHAVIOR_*`.
        public var insetsBehavior: Int32 = 0

        /// `WindowInsets.Type.*` bits: the insets to avoid, at first the system
        /// bars, which Android 14 added to.
        public var fitInsetsTypes: Int32 = AndroidRelease.current >= .android14 ? 0x207 : 0x7

        /// `WindowInsets.Side.*` bits: the sides to avoid insets on.
        public var fitInsetsSides: Int32 = 0xF

        public var fitsInsetsIgnoringVisibility: Bool = false
        public var prefersMinimalPostProcessing: Bool = false

        /// Android 12 and later.
        public var blurBehindRadius: Int32 = 0

        /// `InsetsState.ITYPE_*`: the insets the window gives others. Android 11
        /// through 13. Java cannot read an empty list, so it is sent as none.
        public var providesInsetsTypes: [Int32]?

        /// How much less than its frame the window gives for each of
        /// ``providesInsetsTypes``. Android 12L and 13 only, as is
        /// ``providedInternalImeInsets``.
        ///
        /// Android 12L has one value for every type: the first is sent, and
        /// zero insets, its default, are read as `nil`.
        public var providedInternalInsets: [Insets?]?

        /// As ``providedInternalInsets``, for the input method.
        public var providedInternalImeInsets: [Insets?]?

        /// Rounded corners are relative to the area the window leaves. Android
        /// 13 and 14.
        public var insetsRoundedCornerFrame = false

        /// Whether the wallpaper behind the window gets its touches. Android 14
        /// and later.
        public var wallpaperTouchEventsEnabled = true

        /// The insets the window gives others. Android 14 and later.
        public var providedInsets: [InsetsFrameProvider]?

        /// `WindowInsets.Type.*` bits: the bars shown whatever other windows
        /// ask. Android 15 and later.
        public var forciblyShownTypes: Int32 = 0

        /// What to use instead in each `Surface.ROTATION_*`, which must not have
        /// any of their own. Android 12L and later.
        public var paramsForRotation: [LayoutParams?]?

        /// `DISPLAY_FLAG_*`. Android 14 and later.
        public var displayFlags: Int32 = 0

        /// Android 15 and later, as are ``frameRateBoostOnTouch`` and
        /// ``isFrameRatePowerSavingsBalanced``.
        public var desiredHdrHeadroom: Float = 0
        public var frameRateBoostOnTouch = true
        public var isFrameRatePowerSavingsBalanced = true

        public init() {}

        /// Rotations can have parameters of their own, so a sender can nest
        /// them.
        public init(from reader: inout Parcel.Reader) throws {
            self = try Nesting.deeper(&reader) { try Self(contentsFrom: &$0) }
        }

        private init(contentsFrom reader: inout Parcel.Reader) throws {
            self.init()
            try readLayout(from: &reader)
            try readAppearance(from: &reader)
            try readProvidedInsets(from: &reader)
        }

        @inline(never)
        private mutating func readLayout(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            width = try reader.readInt32()
            height = try reader.readInt32()
            x = try reader.readInt32()
            y = try reader.readInt32()
            type = try reader.readInt32()
            flags = try reader.readInt32()
            privateFlags = try reader.readInt32()
            softInputMode = try reader.readInt32()
            layoutInDisplayCutoutMode = try reader.readInt32()
            gravity = try reader.readInt32()
            horizontalMargin = try reader.readFloat()
            verticalMargin = try reader.readFloat()
            format = try reader.readInt32()
            windowAnimations = try reader.readInt32()
            alpha = try reader.readFloat()
            dimAmount = try reader.readFloat()
            screenBrightness = try reader.readFloat()
            buttonBrightness = try reader.readFloat()
            rotationAnimation = try reader.readInt32()
            token = try reader.readToken()
            if release >= .android12 { windowContextToken = try reader.readToken() }
            packageName = try reader.readString()
            title = try reader.readCharSequence()
            screenOrientation = try reader.readInt32()
            preferredRefreshRate = try reader.readFloat()
            preferredDisplayModeId = try reader.readInt32()
            if release >= .android12 { preferredMinDisplayRefreshRate = try reader.readFloat() }
            if release >= .android12 { preferredMaxDisplayRefreshRate = try reader.readFloat() }
        }

        @inline(never)
        private mutating func readAppearance(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            systemUiVisibility = try reader.readInt32()
            subtreeSystemUiVisibility = try reader.readInt32()
            hasSystemUiListeners = try reader.readBool()
            inputFeatures = try reader.readInt32()
            userActivityTimeout = try reader.readInt64()
            surfaceInsets = try Rect(from: &reader)
            hasManualSurfaceInsets = try reader.readBool()
            if release >= .android12 { receivesInsetsIgnoringZOrder = try reader.readBool() }
            preservesPreviousSurfaceInsets = try reader.readBool()
            accessibilityIdOfAnchor = try reader.readInt64()
            accessibilityTitle = try reader.readCharSequence()
            colorMode = try reader.readInt32()
            hideTimeoutMilliseconds = try reader.readInt64()
            insetsAppearance = try reader.readInt32()
            insetsBehavior = try reader.readInt32()
            fitInsetsTypes = try reader.readInt32()
            fitInsetsSides = try reader.readInt32()
            fitsInsetsIgnoringVisibility = try reader.readBool()
            prefersMinimalPostProcessing = try reader.readBool()
            if release >= .android12 { blurBehindRadius = try reader.readInt32() }
        }

        @inline(never)
        private mutating func readProvidedInsets(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            guard release >= .android14 else {
                let count = try reader.readInt32()
                if count > 0 {
                    providesInsetsTypes = try reader.readInt32Array()
                    guard providesInsetsTypes?.count == Int(count) else { throw ParcelError.invalidLength(count) }
                }
                guard release >= .android12L else { return }
                if release >= .android13 {
                    providedInternalInsets = try Self.readCounted(Insets.self, from: &reader)
                    providedInternalImeInsets = try Self.readCounted(Insets.self, from: &reader)
                    insetsRoundedCornerFrame = try reader.readBool()
                } else {
                    providedInternalInsets = try Self.readSingle(from: &reader)
                    providedInternalImeInsets = try Self.readSingle(from: &reader)
                }
                paramsForRotation = try Self.readCounted(LayoutParams.self, from: &reader)
                return
            }
            if release == .android14 { insetsRoundedCornerFrame = try reader.readBool() }
            wallpaperTouchEventsEnabled = try reader.readBool()
            providedInsets = try reader.readTypedArray(InsetsFrameProvider.self)
            if release >= .android15 { forciblyShownTypes = try reader.readInt32() }
            paramsForRotation = try reader.readSparselyTypedArray(LayoutParams.self)
            displayFlags = try reader.readInt32()
            guard release >= .android15 else { return }
            desiredHdrHeadroom = try reader.readFloat()
            frameRateBoostOnTouch = try reader.readBool()
            isFrameRatePowerSavingsBalanced = try reader.readBool()
        }

        /// Android 12L's insets for every provided type, which are never null.
        private static func readSingle(from reader: inout Parcel.Reader) throws -> [Insets?]? {
            let insets = try Insets(from: &reader)
            return insets == Insets() ? nil : [insets]
        }

        /// The optional arrays of Android 12L and 13: a count, which is `0` for null, then
        /// the array, which has the count again.
        private static func readCounted<Element: BinderParcelable>(
            _ type: Element.Type, from reader: inout Parcel.Reader
        ) throws -> [Element?]? {
            let count = try reader.readInt32()
            guard count > 0 else { return nil }
            return try reader.readTypedArray(Element.self, count: Int(count))
        }

        public func write(to parcel: inout Parcel) throws {
            try writeLayout(to: &parcel)
            try writeAppearance(to: &parcel)
            try writeProvidedInsets(to: &parcel)
        }

        @inline(never)
        private func writeLayout(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(width)
            parcel.append(height)
            parcel.append(x)
            parcel.append(y)
            parcel.append(type)
            parcel.append(flags)
            parcel.append(privateFlags)
            parcel.append(softInputMode)
            parcel.append(layoutInDisplayCutoutMode)
            parcel.append(gravity)
            parcel.appendFloat(horizontalMargin)
            parcel.appendFloat(verticalMargin)
            parcel.append(format)
            parcel.append(windowAnimations)
            parcel.appendFloat(alpha)
            parcel.appendFloat(dimAmount)
            parcel.appendFloat(screenBrightness)
            parcel.appendFloat(buttonBrightness)
            parcel.append(rotationAnimation)
            parcel.appendToken(token)
            if release >= .android12 { parcel.appendToken(windowContextToken) }
            parcel.appendOptionalString(packageName)
            try parcel.appendCharSequence(title)
            parcel.append(screenOrientation)
            parcel.appendFloat(preferredRefreshRate)
            parcel.append(preferredDisplayModeId)
            if release >= .android12 { parcel.appendFloat(preferredMinDisplayRefreshRate) }
            if release >= .android12 { parcel.appendFloat(preferredMaxDisplayRefreshRate) }
        }

        @inline(never)
        private func writeAppearance(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(systemUiVisibility)
            parcel.append(subtreeSystemUiVisibility)
            parcel.append(hasSystemUiListeners)
            parcel.append(inputFeatures)
            parcel.append(userActivityTimeout)
            try surfaceInsets.write(to: &parcel)
            parcel.append(hasManualSurfaceInsets)
            if release >= .android12 { parcel.append(receivesInsetsIgnoringZOrder) }
            parcel.append(preservesPreviousSurfaceInsets)
            parcel.append(accessibilityIdOfAnchor)
            try parcel.appendCharSequence(accessibilityTitle)
            parcel.append(colorMode)
            parcel.append(hideTimeoutMilliseconds)
            parcel.append(insetsAppearance)
            parcel.append(insetsBehavior)
            parcel.append(fitInsetsTypes)
            parcel.append(fitInsetsSides)
            parcel.append(fitsInsetsIgnoringVisibility)
            parcel.append(prefersMinimalPostProcessing)
            if release >= .android12 { parcel.append(blurBehindRadius) }
        }

        @inline(never)
        private func writeProvidedInsets(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            guard release >= .android14 else {
                let types = providesInsetsTypes ?? []
                parcel.append(Int32(types.count))
                if !types.isEmpty { parcel.appendInt32Array(types) }
                guard release >= .android12L else { return }
                if release >= .android13 {
                    try Self.writeCounted(providedInternalInsets, to: &parcel)
                    try Self.writeCounted(providedInternalImeInsets, to: &parcel)
                    parcel.append(insetsRoundedCornerFrame)
                } else {
                    for insets in [providedInternalInsets, providedInternalImeInsets] {
                        try ((insets?.first ?? nil) ?? Insets()).write(to: &parcel)
                    }
                }
                try Self.writeCounted(paramsForRotation, to: &parcel)
                return
            }
            if release == .android14 { parcel.append(insetsRoundedCornerFrame) }
            parcel.append(wallpaperTouchEventsEnabled)
            try parcel.appendTypedArray(providedInsets)
            if release >= .android15 { parcel.append(forciblyShownTypes) }
            try parcel.appendSparselyTypedArray(paramsForRotation)
            parcel.append(displayFlags)
            guard release >= .android15 else { return }
            parcel.appendFloat(desiredHdrHeadroom)
            parcel.append(frameRateBoostOnTouch)
            parcel.append(isFrameRatePowerSavingsBalanced)
        }

        /// As ``readCounted(_:from:)`` reads. Java writes an empty array's count
        /// twice, which it then misreads, so it is written as null here.
        private static func writeCounted<Element: BinderParcelable>(_ values: [Element?]?, to parcel: inout Parcel) throws {
            let values = values ?? []
            parcel.append(Int32(values.count))
            if !values.isEmpty { try parcel.appendSparselyTypedArray(values) }
        }
    }
}
