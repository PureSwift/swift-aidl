import Binder

/// `android.graphics.Insets`: four inset distances.
///
/// Matches `Insets.writeToParcel`, unchanged from Android 11 through 16: left,
/// top, right, then bottom.
public struct Insets: BinderParcelable, Hashable, Sendable {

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

    public init(from reader: inout Parcel.Reader) throws {
        self.init(left: try reader.readInt32(), top: try reader.readInt32(), right: try reader.readInt32(), bottom: try reader.readInt32())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(left)
        parcel.append(top)
        parcel.append(right)
        parcel.append(bottom)
    }
}
