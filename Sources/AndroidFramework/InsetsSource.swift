import Binder

/// `android.view.InsetsSource`: one thing that covers the edge of a display,
/// such as the status bar or the input method.
///
/// Matches `InsetsSource.writeToParcel` for ``AndroidRelease/current``:
///
/// | Release | Change |
/// |---|---|
/// | 11 | the type, optional frames, and whether it is visible |
/// | 12 | the frame is always there |
/// | 13 | ``insetsRoundedCornerFrame`` added at the end |
/// | 14 | ``id`` added before the type, and ``flags`` before the corner frame |
/// | 15 | ``sideHint`` and ``boundingRects`` replace the corner frame |
public struct InsetsSource: BinderParcelable, Hashable, Sendable {

    /// The owner's hash, the index and the type, packed as Java packs them.
    /// Android 14 added it.
    public var id: Int32 = 0

    /// Through Android 13, one of `InsetsState.ITYPE_*`, such as `0` for the
    /// status bar. From Android 14, one of the `WindowInsets.Type` bits, such
    /// as `1` for the status bars.
    public var type: Int32

    /// Where it is on the display.
    public var frame: Rect

    /// Where it is visible, if that is not all of ``frame``.
    public var visibleFrame: Rect?
    public var isVisible: Bool

    /// `FLAG_*`. Android 14 added it.
    public var flags: Int32 = 0

    /// Rounded corners are relative to the area this leaves. Android 13 and 14
    /// only; later releases have a flag for it.
    public var insetsRoundedCornerFrame = false

    /// The side it takes when its frame does not tell: `0` none, `1` left, `2`
    /// top, `3` right, `4` bottom. Android 15 added it.
    public var sideHint: Int32 = 0

    /// The parts of the frame that are covered, if not all. Android 15 added
    /// it.
    public var boundingRects: [Rect]?

    public init(id: Int32 = 0, type: Int32, frame: Rect = Rect(), isVisible: Bool = true) {
        self.id = id
        self.type = type
        self.frame = frame
        self.isVisible = isVisible
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        if release >= .android14 { id = try reader.readInt32() }
        type = try reader.readInt32()
        frame = release >= .android12 ? try Rect(from: &reader) : try reader.readPresent(Rect.self) ?? Rect()
        visibleFrame = try reader.readPresent(Rect.self)
        isVisible = try reader.readBool()
        if release >= .android14 { flags = try reader.readInt32() }
        if release >= .android15 {
            sideHint = try reader.readInt32()
            boundingRects = try reader.readTypedArray(Rect.self)
        } else if release >= .android13 {
            insetsRoundedCornerFrame = try reader.readBool()
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        if release >= .android14 { parcel.append(id) }
        parcel.append(type)
        if release >= .android12 { try frame.write(to: &parcel) } else { try parcel.appendPresent(frame) }
        try parcel.appendPresent(visibleFrame)
        parcel.append(isVisible)
        if release >= .android14 { parcel.append(flags) }
        if release >= .android15 {
            parcel.append(sideHint)
            try parcel.appendTypedArray(boundingRects)
        } else if release >= .android13 {
            parcel.append(insetsRoundedCornerFrame)
        }
    }
}
