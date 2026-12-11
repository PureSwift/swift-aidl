import Binder

/// `android.graphics.RectF`: a floating-point rectangle.
///
/// Matches `RectF.writeToParcel`: `left`, `top`, `right` and `bottom`, each as
/// a `float`.
public struct RectF: BinderParcelable, Hashable, Sendable {

    public var left: Float
    public var top: Float
    public var right: Float
    public var bottom: Float

    public init(left: Float = 0, top: Float = 0, right: Float = 0, bottom: Float = 0) {
        self.left = left
        self.top = top
        self.right = right
        self.bottom = bottom
    }

    /// `right - left`, as Java's `width()` computes it.
    public var width: Float { right - left }

    /// `bottom - top`, as Java's `height()` computes it.
    public var height: Float { bottom - top }

    public init(from reader: inout Parcel.Reader) throws {
        self.left = try reader.readFloat()
        self.top = try reader.readFloat()
        self.right = try reader.readFloat()
        self.bottom = try reader.readFloat()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendFloat(left)
        parcel.appendFloat(top)
        parcel.appendFloat(right)
        parcel.appendFloat(bottom)
    }
}
