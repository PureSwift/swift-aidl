import Binder

/// `android.graphics.Region`: an area made of rectangles.
///
/// Java parcels a region natively, the same way on Android 11 through 16:
/// `Region_writeToParcel` walks Skia's region and writes each rectangle's
/// `left`, `top`, `right` and `bottom` as one `int32` array, and
/// `Region_createFromParcel` unions those rectangles back together.
///
/// Read regions hold Skia's rectangles: sorted top to bottom, then left to
/// right, and never overlapping. Rectangles written here may overlap; the
/// receiver takes their union. Two regions that cover the same area but list
/// different rectangles are not equal here.
public struct Region: BinderParcelable, Hashable, Sendable {

    /// The rectangles whose union is the region. Empty for an empty region.
    public var rects: [Rect]

    public init(rects: [Rect] = []) {
        self.rects = rects
    }

    /// A region of one rectangle, or an empty region when `rect` is empty.
    public init(_ rect: Rect) {
        self.rects = rect.left < rect.right && rect.top < rect.bottom ? [rect] : []
    }

    /// Whether the region covers no area.
    public var isEmpty: Bool {
        rects.allSatisfy { $0.left >= $0.right || $0.top >= $0.bottom }
    }

    public init(from reader: inout Parcel.Reader) throws {
        // A null array leaves `readVector`'s vector empty, and Java gets an
        // empty region; any other count must be whole rectangles.
        let values = try reader.readInt32Array() ?? []
        guard values.count % 4 == 0 else { throw RegionError.partialRectangle(count: values.count) }
        self.rects = stride(from: 0, to: values.count, by: 4).map { index in
            Rect(left: values[index], top: values[index + 1], right: values[index + 2], bottom: values[index + 3])
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendInt32Array(rects.flatMap { [$0.left, $0.top, $0.right, $0.bottom] })
    }
}

/// Errors reading a ``Region``.
public enum RegionError: Error, Equatable, Sendable {

    /// The array's length is not a multiple of four, so Java's
    /// `createFromParcel` throws.
    case partialRectangle(count: Int)
}
