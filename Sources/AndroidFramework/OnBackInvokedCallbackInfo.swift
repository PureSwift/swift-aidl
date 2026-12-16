import Binder

/// `android.window.OnBackInvokedCallbackInfo`: what to call when the user
/// goes back.
///
/// Matches `OnBackInvokedCallbackInfo.writeToParcel` for
/// ``AndroidRelease/current``, from Android 13, which added it.
public struct OnBackInvokedCallbackInfo: BinderParcelable, Equatable, Sendable {

    /// The app's `IOnBackInvokedCallback`.
    @SameBinder public var callback: (any IBinder)? = nil

    /// `OnBackInvokedDispatcher.PRIORITY_*`.
    public var priority: Int32

    /// The callback follows the gesture. Android 14 and later.
    public var isAnimationCallback = false

    /// `OVERRIDE_*`: what the system can do by itself. Android 16 and later.
    public var overrideBehavior: Int32 = 0

    public init(callback: (any IBinder)?, priority: Int32) {
        self.callback = callback
        self.priority = priority
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        callback = try reader.readStrongBinder()
        priority = try reader.readInt32()
        if release >= .android14 { isAnimationCallback = try reader.readBool() }
        if release >= .android16 { overrideBehavior = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendStrongBinder(callback)
        parcel.append(priority)
        if release >= .android14 { parcel.append(isAnimationCallback) }
        if release >= .android16 { parcel.append(overrideBehavior) }
    }
}
