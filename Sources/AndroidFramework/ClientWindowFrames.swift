import Binder

/// `android.window.ClientWindowFrames`: where the system put a window.
///
/// Matches `ClientWindowFrames.writeToParcel` for ``AndroidRelease/current``:
///
/// | Release | Change |
/// |---|---|
/// | 12 | the frame, display frame and ``backdropFrame`` |
/// | 13 | ``parentFrame`` in place of the backdrop; ``isParentFrameClippedByDisplayCutout`` added |
/// | 14 | ``attachedFrame`` added before that, and ``compatScale`` after |
/// | 16 | ``sequence`` added |
public struct ClientWindowFrames: BinderParcelable, Hashable, Sendable {

    public var frame: Rect

    /// The display without the system bars, which decides the insets.
    public var displayFrame: Rect

    /// What the window draws its background in while it is resized. Android
    /// 12 and 12L.
    public var backdropFrame = Rect()

    /// What the window was laid out in. Android 13 and later.
    public var parentFrame = Rect()

    /// The frame of the window this one is attached to. Android 14 and later.
    public var attachedFrame: Rect?

    /// Android 13 and later.
    public var isParentFrameClippedByDisplayCutout = false

    /// Android 14 and later.
    public var compatScale: Float = 1

    /// Counts the changes, so that old frames can be told from new ones.
    /// Android 16 added it.
    public var sequence: Int32 = .min

    public init(frame: Rect = Rect(), displayFrame: Rect = Rect()) {
        self.frame = frame
        self.displayFrame = displayFrame
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        frame = try Rect(from: &reader)
        displayFrame = try Rect(from: &reader)
        guard release >= .android13 else {
            backdropFrame = try Rect(from: &reader)
            return
        }
        parentFrame = try Rect(from: &reader)
        if release >= .android14 { attachedFrame = try reader.readPresent(Rect.self) }
        isParentFrameClippedByDisplayCutout = try reader.readBool()
        if release >= .android14 { compatScale = try reader.readFloat() }
        if release >= .android16 { sequence = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try frame.write(to: &parcel)
        try displayFrame.write(to: &parcel)
        guard release >= .android13 else {
            try backdropFrame.write(to: &parcel)
            return
        }
        try parentFrame.write(to: &parcel)
        if release >= .android14 { try parcel.appendPresent(attachedFrame) }
        parcel.append(isParentFrameClippedByDisplayCutout)
        if release >= .android14 { parcel.appendFloat(compatScale) }
        if release >= .android16 { parcel.append(sequence) }
    }
}
