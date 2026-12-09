import Binder

/// `android.graphics.Rect`: an integer rectangle.
///
/// Matches `Rect.writeToParcel`: `left`, `top`, `right` and `bottom`, each as
/// an `int32`.
public struct Rect: BinderParcelable, Hashable, Sendable {

    public var left: Int32
    public var top: Int32
    public var right: Int32
    public var bottom: Int32

    public init(left: Int32 = 0, top: Int32 = 0, right: Int32 = 0, bottom: Int32 = 0) {
        self.left = left
        self.top = top
        self.right = right
        self.bottom = bottom
    }

    /// `right - left`, as Java's `width()` computes it.
    public var width: Int32 { right &- left }

    /// `bottom - top`, as Java's `height()` computes it.
    public var height: Int32 { bottom &- top }

    public init(from reader: inout Parcel.Reader) throws {
        self.left = try reader.readInt32()
        self.top = try reader.readInt32()
        self.right = try reader.readInt32()
        self.bottom = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(left)
        parcel.append(top)
        parcel.append(right)
        parcel.append(bottom)
    }
}
