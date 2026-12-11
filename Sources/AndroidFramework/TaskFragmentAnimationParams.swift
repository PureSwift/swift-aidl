import Binder

/// `android.window.TaskFragmentAnimationParams`: how a task fragment
/// animates. Android 14 added it.
///
/// Matches `TaskFragmentAnimationParams.writeToParcel`: the background color,
/// then, since Android 15, the open, change and close animation resource IDs.
public struct TaskFragmentAnimationParams: BinderParcelable, Hashable, Sendable {

    /// ARGB; `0` for the theme's default.
    public var animationBackgroundColor: Int32 = 0

    /// `0` for the default. Android 15 added it, as it did the next two.
    public var openAnimationResId: Int32 = 0
    public var changeAnimationResId: Int32 = 0
    public var closeAnimationResId: Int32 = 0

    public init(animationBackgroundColor: Int32 = 0) {
        self.animationBackgroundColor = animationBackgroundColor
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(animationBackgroundColor: try reader.readInt32())
        guard AndroidRelease.current >= .android15 else { return }
        openAnimationResId = try reader.readInt32()
        changeAnimationResId = try reader.readInt32()
        closeAnimationResId = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(animationBackgroundColor)
        guard AndroidRelease.current >= .android15 else { return }
        parcel.append(openAnimationResId)
        parcel.append(changeAnimationResId)
        parcel.append(closeAnimationResId)
    }
}
