import Binder

/// `android.window.TaskFragmentOperation`: one operation on a task fragment.
/// Android 14 added it.
///
/// Matches `TaskFragmentOperation.writeToParcel` for ``AndroidRelease/current``:
/// the operation type, the creation parameters, the activity token, the
/// activity intent, a bundle, the secondary fragment token and the animation
/// parameters; Android 15 adds a boolean value and a surface transaction.
///
/// A surface transaction is native data this library cannot read or write, so
/// one is always written as absent, and reading one throws
/// ``WindowContainerTransactionError/surfaceTransaction``.
public struct TaskFragmentOperation: BinderParcelable, Equatable, Sendable {

    /// `OP_TYPE_*`.
    public var type: Int32
    public var creationParams: TaskFragmentCreationParams?
    public var activityToken: BinderToken?
    public var activityIntent: Intent?
    public var bundle: Bundle?
    public var secondaryFragmentToken: BinderToken?
    public var animationParams: TaskFragmentAnimationParams?

    /// Android 15 added it.
    public var booleanValue: Bool = false

    public init(type: Int32) {
        self.type = type
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(type: try reader.readInt32())
        creationParams = try reader.readPresent(TaskFragmentCreationParams.self)
        activityToken = try reader.readToken()
        activityIntent = try reader.readPresent(Intent.self)
        bundle = try reader.readBundle()
        secondaryFragmentToken = try reader.readToken()
        animationParams = try reader.readPresent(TaskFragmentAnimationParams.self)
        guard AndroidRelease.current >= .android15 else { return }
        booleanValue = try reader.readBool()
        guard try reader.readInt32() == 0 else { throw WindowContainerTransactionError.surfaceTransaction }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(type)
        try parcel.appendPresent(creationParams)
        parcel.appendToken(activityToken)
        try parcel.appendPresent(activityIntent)
        try parcel.appendBundle(bundle)
        parcel.appendToken(secondaryFragmentToken)
        try parcel.appendPresent(animationParams)
        guard AndroidRelease.current >= .android15 else { return }
        parcel.append(booleanValue)
        parcel.append(Int32(0))  // no surface transaction
    }
}
