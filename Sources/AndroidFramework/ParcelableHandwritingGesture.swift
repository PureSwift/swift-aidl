import Binder

/// `android.view.inputmethod.ParcelableHandwritingGesture`: an edit drawn with
/// a stylus, such as circling a word to select it.
///
/// Matches `ParcelableHandwritingGesture.writeToParcel`, unchanged from
/// Android 14, which added it, through 16: the `GESTURE_TYPE_*`, then the
/// fields of that `HandwritingGesture` class.
///
/// Positions are on the screen. The `granularity` of the text to take is
/// `GRANULARITY_WORD` (`1`) or `GRANULARITY_CHARACTER` (`2`), and the
/// `fallback` is what to type if the editor does not support the gesture.
public enum ParcelableHandwritingGesture: BinderParcelable, Sendable {

    /// `SelectGesture`.
    case select(RectF, granularity: Int32, fallback: String?)

    /// `SelectRangeGesture`: from the text in one area to that in another.
    case selectRange(from: RectF, to: RectF, granularity: Int32, fallback: String?)

    /// `InsertGesture`.
    case insert(String, at: PointF, fallback: String?)

    /// `InsertModeGesture`: make room to write, until the signal's token is
    /// cancelled.
    case insertMode(at: PointF, cancellationToken: (any IBinder)?, fallback: String?)

    /// `DeleteGesture`.
    case delete(RectF, granularity: Int32, fallback: String?)

    /// `DeleteRangeGesture`.
    case deleteRange(from: RectF, to: RectF, granularity: Int32, fallback: String?)

    /// `JoinOrSplitGesture`: take out the space at a point, or add one.
    case joinOrSplit(at: PointF, fallback: String?)

    /// `RemoveSpaceGesture`: take out the spaces along a line.
    case removeSpace(from: PointF, to: PointF, fallback: String?)

    /// `HandwritingGesture.GESTURE_TYPE_*`.
    public var type: Int32 {
        switch self {
        case .select: 1 << 0
        case .insert: 1 << 1
        case .delete: 1 << 2
        case .removeSpace: 1 << 3
        case .joinOrSplit: 1 << 4
        case .selectRange: 1 << 5
        case .deleteRange: 1 << 6
        case .insertMode: 1 << 7
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        let type = try reader.readInt32()
        switch type {
        case 1 << 0, 1 << 2:
            let (fallback, granularity) = (try reader.readString8(), try reader.readInt32())
            let area = try Self.readArea(from: &reader)
            self = type == 1 << 0
                ? .select(area, granularity: granularity, fallback: fallback)
                : .delete(area, granularity: granularity, fallback: fallback)
        case 1 << 5, 1 << 6:
            let (fallback, granularity) = (try reader.readString8(), try reader.readInt32())
            let (start, end) = (try Self.readArea(from: &reader), try Self.readArea(from: &reader))
            self = type == 1 << 5
                ? .selectRange(from: start, to: end, granularity: granularity, fallback: fallback)
                : .deleteRange(from: start, to: end, granularity: granularity, fallback: fallback)
        case 1 << 1:
            let (fallback, text) = (try reader.readString8(), try reader.readString8())
            self = .insert(text ?? "", at: try Self.readPoint(from: &reader), fallback: fallback)
        case 1 << 7:
            let fallback = try reader.readString8()
            let point = try Self.readPoint(from: &reader)
            self = .insertMode(at: point, cancellationToken: try reader.readStrongBinder(), fallback: fallback)
        case 1 << 4:
            let point = try Self.readPoint(from: &reader)
            self = .joinOrSplit(at: point, fallback: try reader.readString8())
        case 1 << 3:
            let (start, end) = (try Self.readPoint(from: &reader), try Self.readPoint(from: &reader))
            self = .removeSpace(from: start, to: end, fallback: try reader.readString8())
        default:
            // Java throws too.
            throw ParcelError.invalidLength(type)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(type)
        switch self {
        case let .select(area, granularity, fallback), let .delete(area, granularity, fallback):
            parcel.appendString8(fallback)
            parcel.append(granularity)
            try parcel.appendPresent(area)
        case let .selectRange(start, end, granularity, fallback), let .deleteRange(start, end, granularity, fallback):
            parcel.appendString8(fallback)
            parcel.append(granularity)
            try parcel.appendPresent(start)
            try parcel.appendPresent(end)
        case let .insert(text, point, fallback):
            parcel.appendString8(fallback)
            parcel.appendString8(text)
            try parcel.appendPresent(point)
        case let .insertMode(point, token, fallback):
            parcel.appendString8(fallback)
            try parcel.appendPresent(point)
            parcel.appendStrongBinder(token)
        case let .joinOrSplit(point, fallback):
            try parcel.appendPresent(point)
            parcel.appendString8(fallback)
        case let .removeSpace(start, end, fallback):
            try parcel.appendPresent(start)
            try parcel.appendPresent(end)
            parcel.appendString8(fallback)
        }
    }

    private static func readArea(from reader: inout Parcel.Reader) throws -> RectF {
        guard let area = try reader.readPresent(RectF.self) else { throw ParcelError.invalidLength(0) }
        return area
    }

    private static func readPoint(from reader: inout Parcel.Reader) throws -> PointF {
        guard let point = try reader.readPresent(PointF.self) else { throw ParcelError.invalidLength(0) }
        return point
    }
}

extension ParcelableHandwritingGesture: Equatable {

    /// Equal when they hold the same token object and their fields match.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case let (.select(a, b, c), .select(d, e, f)), let (.delete(a, b, c), .delete(d, e, f)):
            (a, b, c) == (d, e, f)
        case let (.selectRange(a, b, c, d), .selectRange(e, f, g, h)),
            let (.deleteRange(a, b, c, d), .deleteRange(e, f, g, h)):
            (a, b, c, d) == (e, f, g, h)
        case let (.insert(a, b, c), .insert(d, e, f)): (a, b, c) == (d, e, f)
        case let (.insertMode(a, b, c), .insertMode(d, e, f)): a == d && b === e && c == f
        case let (.joinOrSplit(a, b), .joinOrSplit(c, d)): (a, b) == (c, d)
        case let (.removeSpace(a, b, c), .removeSpace(d, e, f)): (a, b, c) == (d, e, f)
        default: false
        }
    }
}
