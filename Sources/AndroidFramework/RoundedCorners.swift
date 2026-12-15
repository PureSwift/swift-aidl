import Binder

/// `android.view.RoundedCorner`: one rounded corner of a display.
///
/// Matches `RoundedCorner.writeToParcel`, unchanged from Android 12 through
/// 16: the position, radius, then the center.
public struct RoundedCorner: BinderParcelable, Hashable, Sendable {

    /// `POSITION_*`: `0` top left, `1` top right, `2` bottom right, `3` bottom
    /// left.
    public var position: Int32
    public var radius: Int32
    public var center: Point

    public init(position: Int32, radius: Int32 = 0, center: Point = Point()) {
        self.position = position
        self.radius = radius
        self.center = center
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(position: try reader.readInt32(), radius: try reader.readInt32(), center: try Point(from: &reader))
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(position)
        parcel.append(radius)
        try center.write(to: &parcel)
    }
}

/// `android.view.RoundedCorners`: the rounded corners of a display.
///
/// Matches `RoundedCorners.writeToParcel`, unchanged from Android 12, which
/// added it, through 16: `0` for square corners, or `1` and the four corners.
public struct RoundedCorners: BinderParcelable, Hashable, Sendable {

    /// Java's `NO_ROUNDED_CORNERS`: a display with square corners.
    public static let noRoundedCorners = RoundedCorners()

    public var topLeft: RoundedCorner?
    public var topRight: RoundedCorner?
    public var bottomRight: RoundedCorner?
    public var bottomLeft: RoundedCorner?

    public init(
        topLeft: RoundedCorner? = RoundedCorner(position: 0), topRight: RoundedCorner? = RoundedCorner(position: 1),
        bottomRight: RoundedCorner? = RoundedCorner(position: 2), bottomLeft: RoundedCorner? = RoundedCorner(position: 3)
    ) {
        self.topLeft = topLeft
        self.topRight = topRight
        self.bottomRight = bottomRight
        self.bottomLeft = bottomLeft
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init()
        guard try reader.readInt32() != 0 else { return }
        let corners = try reader.readTypedArray(RoundedCorner.self, count: 4)
        self.init(topLeft: corners[0], topRight: corners[1], bottomRight: corners[2], bottomLeft: corners[3])
    }

    public func write(to parcel: inout Parcel) throws {
        guard self != Self.noRoundedCorners else {
            parcel.append(Int32(0))
            return
        }
        parcel.append(Int32(1))
        try parcel.appendSparselyTypedArray([topLeft, topRight, bottomRight, bottomLeft])
    }
}
