import Binder

/// `android.graphics.PointF`: a point in floating-point coordinates.
///
/// Matches `PointF.writeToParcel`, unchanged from Android 11 through 16.
public struct PointF: BinderParcelable, Hashable, Sendable {

    public var x: Float
    public var y: Float

    public init(x: Float = 0, y: Float = 0) {
        self.x = x
        self.y = y
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(x: try reader.readFloat(), y: try reader.readFloat())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendFloat(x)
        parcel.appendFloat(y)
    }
}
