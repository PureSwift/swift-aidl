import Binder

/// `android.hardware.input.TouchCalibration`: the affine transform that
/// calibrates a touch device. The defaults are the identity.
///
/// Matches `TouchCalibration.writeToParcel`, unchanged from Android 11
/// through 16: the six values as `float`s, in the order of the properties.
public struct TouchCalibration: BinderParcelable, Hashable, Sendable {

    public var xScale: Float
    public var xyMix: Float
    public var xOffset: Float
    public var yxMix: Float
    public var yScale: Float
    public var yOffset: Float

    public init(
        xScale: Float = 1, xyMix: Float = 0, xOffset: Float = 0, yxMix: Float = 0, yScale: Float = 1,
        yOffset: Float = 0
    ) {
        self.xScale = xScale
        self.xyMix = xyMix
        self.xOffset = xOffset
        self.yxMix = yxMix
        self.yScale = yScale
        self.yOffset = yOffset
    }

    public init(from reader: inout Parcel.Reader) throws {
        xScale = try reader.readFloat()
        xyMix = try reader.readFloat()
        xOffset = try reader.readFloat()
        yxMix = try reader.readFloat()
        yScale = try reader.readFloat()
        yOffset = try reader.readFloat()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendFloat(xScale)
        parcel.appendFloat(xyMix)
        parcel.appendFloat(xOffset)
        parcel.appendFloat(yxMix)
        parcel.appendFloat(yScale)
        parcel.appendFloat(yOffset)
    }
}
