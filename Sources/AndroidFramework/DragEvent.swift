import Binder

/// `android.view.DragEvent`: something that happened to a drag over a window.
///
/// Matches `DragEvent.writeToParcel` for ``AndroidRelease/current``: the
/// action, position and result, then each object behind an `int32` of `1`, or
/// `0` for none. Android 12 adds ``offsetX``, ``offsetY`` and
/// ``dragSurface``, and 15 ``flags``.
public struct DragEvent: BinderParcelable, Sendable {

    /// `ACTION_DRAG_*`, or `ACTION_DROP`.
    public var action: Int32

    /// Where the pointer is in the window.
    public var x: Float
    public var y: Float

    /// Where the pointer is in the dragged picture. Android 12 and later.
    public var offsetX: Float = 0
    public var offsetY: Float = 0

    /// `View.DRAG_FLAG_*`, for windows that intercept every drag. Android 15
    /// and later.
    public var flags: Int32 = 0

    /// Whether the drop was taken, when the drag has ended.
    public var dragResult = false

    /// What is dragged, when it is dropped.
    public var clipData: ClipData?

    public var clipDescription: ClipDescription?

    /// The dragged picture, for windows that intercept every drag. Android 12
    /// and later.
    public var dragSurface: SurfaceControl?

    /// The `IDragAndDropPermissions` to take the permissions that come with
    /// the content.
    public var permissions: (any IBinder)?

    public init(action: Int32, x: Float = 0, y: Float = 0) {
        self.action = action
        self.x = x
        self.y = y
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(action: try reader.readInt32(), x: try reader.readFloat(), y: try reader.readFloat())
        if release >= .android12 {
            offsetX = try reader.readFloat()
            offsetY = try reader.readFloat()
        }
        if release >= .android15 { flags = try reader.readInt32() }
        dragResult = try reader.readInt32() != 0
        clipData = try reader.readPresent(ClipData.self)
        clipDescription = try reader.readPresent(ClipDescription.self)
        if release >= .android12 { dragSurface = try reader.readPresent(SurfaceControl.self) }
        if try reader.readInt32() != 0 { permissions = try reader.readStrongBinder() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(action)
        parcel.appendFloat(x)
        parcel.appendFloat(y)
        if release >= .android12 {
            parcel.appendFloat(offsetX)
            parcel.appendFloat(offsetY)
        }
        if release >= .android15 { parcel.append(flags) }
        parcel.append(dragResult)
        try parcel.appendPresent(clipData)
        try parcel.appendPresent(clipDescription)
        if release >= .android12 { try parcel.appendPresent(dragSurface) }
        parcel.append(permissions != nil)
        if let permissions { parcel.appendStrongBinder(permissions) }
    }
}

extension DragEvent: Equatable {

    /// Equal when they hold the same permissions object and their fields match.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.action == rhs.action && lhs.x == rhs.x && lhs.y == rhs.y && lhs.offsetX == rhs.offsetX
            && lhs.offsetY == rhs.offsetY && lhs.flags == rhs.flags && lhs.dragResult == rhs.dragResult
            && lhs.clipData == rhs.clipData && lhs.clipDescription == rhs.clipDescription
            && lhs.dragSurface == rhs.dragSurface && lhs.permissions === rhs.permissions
    }
}
