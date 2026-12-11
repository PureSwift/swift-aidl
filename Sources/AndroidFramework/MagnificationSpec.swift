import Binder

/// `android.view.MagnificationSpec`: how a display is magnified.
///
/// Matches `MagnificationSpec.writeToParcel`: the scale, then the x and y
/// offsets, each as a `float`.
public struct MagnificationSpec: BinderParcelable, Hashable, Sendable {

    /// The magnification, `1` for none.
    public var scale: Float

    public var offsetX: Float

    public var offsetY: Float

    public init(scale: Float = 1, offsetX: Float = 0, offsetY: Float = 0) {
        self.scale = scale
        self.offsetX = offsetX
        self.offsetY = offsetY
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.scale = try reader.readFloat()
        self.offsetX = try reader.readFloat()
        self.offsetY = try reader.readFloat()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendFloat(scale)
        parcel.appendFloat(offsetX)
        parcel.appendFloat(offsetY)
    }
}
