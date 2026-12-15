import Binder

/// `android.view.InputEvent`: a key or motion event.
///
/// Matches `InputEvent.CREATOR`: a token that says which kind of event
/// follows, which is part of what ``KeyEvent`` and ``MotionEvent`` write.
public enum InputEvent: BinderParcelable, Hashable, Sendable {

    case key(KeyEvent)
    case motion(MotionEvent)

    public init(from reader: inout Parcel.Reader) throws {
        var peek = reader
        let token = try peek.readInt32()
        switch token {
        case KeyEvent.parcelToken: self = .key(try KeyEvent(from: &reader))
        case MotionEvent.parcelToken: self = .motion(try MotionEvent(from: &reader))
        default: throw ParcelError.invalidLength(token)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        switch self {
        case let .key(event): try event.write(to: &parcel)
        case let .motion(event): try event.write(to: &parcel)
        }
    }
}
