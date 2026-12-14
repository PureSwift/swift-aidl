import Binder

/// `android.app.contentsuggestions.SelectionsRequest`: a request for what can
/// be selected in a task's content.
///
/// Matches `SelectionsRequest.writeToParcel`, unchanged from Android 11
/// through 16: the task id as an `int32`, the point with `writeTypedObject`,
/// then the extras as a ``Bundle``.
public struct SelectionsRequest: BinderParcelable, Equatable, Sendable {

    public var taskId: Int32

    /// Where the user pointed, or nil for the whole task.
    public var interestPoint: Point?
    public var extras: Bundle?

    public init(taskId: Int32, interestPoint: Point? = nil, extras: Bundle? = nil) {
        self.taskId = taskId
        self.interestPoint = interestPoint
        self.extras = extras
    }

    public init(from reader: inout Parcel.Reader) throws {
        taskId = try reader.readInt32()
        interestPoint = try reader.readPresent(Point.self)
        extras = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(taskId)
        try parcel.appendPresent(interestPoint)
        try parcel.appendBundle(extras)
    }
}
