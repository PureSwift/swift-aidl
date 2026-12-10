import Binder

/// `android.graphics.Point`: integer x and y coordinates.
///
/// Matches `Point.writeToParcel`: x, then y.
public struct Point: BinderParcelable, Hashable, Sendable {

    public var x: Int32
    public var y: Int32

    public init(x: Int32 = 0, y: Int32 = 0) {
        self.x = x
        self.y = y
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(x: try reader.readInt32(), y: try reader.readInt32())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(x)
        parcel.append(y)
    }
}
