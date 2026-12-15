import Binder

/// `android.view.DisplayShape`: the outline of a display. Android 14 added it.
///
/// Matches `DisplayShape.writeToParcel`, unchanged through Android 16: the
/// specification as a `String8`, the size and ratio, then the rotation, offset
/// and scale.
public struct DisplayShape: BinderParcelable, Hashable, Sendable {

    /// The outline, as SVG path data.
    public var specification: String? = ""
    public var displayWidth: Int32 = 0
    public var displayHeight: Int32 = 0
    public var physicalPixelDisplaySizeRatio: Float = 0

    /// `Surface.ROTATION_*`.
    public var rotation: Int32 = 0
    public var offsetX: Int32 = 0
    public var offsetY: Int32 = 0
    public var scale: Float = 1

    /// Java's `NONE`, a display without a known shape.
    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        specification = try reader.readString8()
        displayWidth = try reader.readInt32()
        displayHeight = try reader.readInt32()
        physicalPixelDisplaySizeRatio = try reader.readFloat()
        rotation = try reader.readInt32()
        offsetX = try reader.readInt32()
        offsetY = try reader.readInt32()
        scale = try reader.readFloat()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(specification)
        parcel.append(displayWidth)
        parcel.append(displayHeight)
        parcel.appendFloat(physicalPixelDisplaySizeRatio)
        parcel.append(rotation)
        parcel.append(offsetX)
        parcel.append(offsetY)
        parcel.appendFloat(scale)
    }
}
