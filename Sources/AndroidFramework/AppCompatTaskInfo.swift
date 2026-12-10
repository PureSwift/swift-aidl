import Binder

/// `android.app.AppCompatTaskInfo`: how the top activity of a task is
/// letterboxed or otherwise adapted for compatibility. Android 15 and later.
///
/// Matches `AppCompatTaskInfo.writeToParcel` for ``AndroidRelease/current``.
/// Android 16 packs the states into one int of flags; Android 15 writes the
/// ones it has as booleans, in its own order. ``flags`` holds them in the
/// Android 16 form for both.
public struct AppCompatTaskInfo: BinderParcelable, Equatable, Sendable {

    /// The `FLAG_*` states of the top activity, as Android 16 numbers them.
    public struct Flags: OptionSet, Hashable, Sendable {
        public var rawValue: Int32
        public init(rawValue: Int32) { self.rawValue = rawValue }

        public static let letterboxEducationEnabled = Flags(rawValue: 1 << 0)
        public static let eligibleForLetterboxEducation = Flags(rawValue: 1 << 1)
        public static let letterboxed = Flags(rawValue: 1 << 2)
        public static let inSizeCompat = Flags(rawValue: 1 << 3)
        public static let letterboxDoubleTapEnabled = Flags(rawValue: 1 << 4)
        public static let fromLetterboxDoubleTap = Flags(rawValue: 1 << 5)
        public static let eligibleForUserAspectRatioButton = Flags(rawValue: 1 << 6)
        public static let systemFullscreenOverride = Flags(rawValue: 1 << 7)
        public static let userFullscreenOverride = Flags(rawValue: 1 << 8)

        /// Android 16 and later.
        public static let hasMinAspectRatioOverride = Flags(rawValue: 1 << 9)

        /// Android 16 and later.
        public static let restartMenuEnabledForDisplayMove = Flags(rawValue: 1 << 10)

        /// Android 16 and later.
        public static let optOutEdgeToEdge = Flags(rawValue: 1 << 11)

        /// The flags Android 15 writes, in its order.
        static let android15Order: [Flags] = [
            .letterboxEducationEnabled, .inSizeCompat, .eligibleForLetterboxEducation, .letterboxDoubleTapEnabled,
            .eligibleForUserAspectRatioButton, .letterboxed, .fromLetterboxDoubleTap,
        ]
    }

    public var flags: Flags = []

    /// `-1` when unset.
    public var letterboxVerticalPosition: Int32 = -1
    public var letterboxHorizontalPosition: Int32 = -1
    public var letterboxWidth: Int32 = -1
    public var letterboxHeight: Int32 = -1

    /// Android 16 and later.
    public var topActivityAppBounds: Rect?

    /// Android 16 and later.
    public var topActivityLetterboxBounds: Rect?

    public var cameraCompatTaskInfo: CameraCompatTaskInfo? = CameraCompatTaskInfo()

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let android16 = AndroidRelease.current >= .android16
        if android16 {
            flags = Flags(rawValue: try reader.readInt32())
        } else {
            for flag in Flags.android15Order where try reader.readBool() { flags.insert(flag) }
        }
        letterboxVerticalPosition = try reader.readInt32()
        letterboxHorizontalPosition = try reader.readInt32()
        letterboxWidth = try reader.readInt32()
        letterboxHeight = try reader.readInt32()
        if android16 {
            topActivityAppBounds = try reader.readPresent(Rect.self)
            topActivityLetterboxBounds = try reader.readPresent(Rect.self)
        } else {
            if try reader.readBool() { flags.insert(.userFullscreenOverride) }
            if try reader.readBool() { flags.insert(.systemFullscreenOverride) }
        }
        cameraCompatTaskInfo = try reader.readPresent(CameraCompatTaskInfo.self)
    }

    public func write(to parcel: inout Parcel) throws {
        let android16 = AndroidRelease.current >= .android16
        if android16 {
            parcel.append(flags.rawValue)
        } else {
            for flag in Flags.android15Order { parcel.append(flags.contains(flag)) }
        }
        parcel.append(letterboxVerticalPosition)
        parcel.append(letterboxHorizontalPosition)
        parcel.append(letterboxWidth)
        parcel.append(letterboxHeight)
        if android16 {
            try parcel.appendPresent(topActivityAppBounds)
            try parcel.appendPresent(topActivityLetterboxBounds)
        } else {
            parcel.append(flags.contains(.userFullscreenOverride))
            parcel.append(flags.contains(.systemFullscreenOverride))
        }
        try parcel.appendPresent(cameraCompatTaskInfo)
    }
}

/// `android.app.CameraCompatTaskInfo`: camera compatibility treatment of a
/// task. Android 15 and later.
///
/// Matches `CameraCompatTaskInfo.writeToParcel` for ``AndroidRelease/current``:
/// Android 15 writes the control state, then the freeform mode; Android 16
/// only the freeform mode.
public struct CameraCompatTaskInfo: BinderParcelable, Hashable, Sendable {

    /// Android 15 only.
    public var cameraCompatControlState: Int32 = 0

    public var freeformCameraCompatMode: Int32 = 0

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        if AndroidRelease.current < .android16 { cameraCompatControlState = try reader.readInt32() }
        freeformCameraCompatMode = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        if AndroidRelease.current < .android16 { parcel.append(cameraCompatControlState) }
        parcel.append(freeformCameraCompatMode)
    }
}
