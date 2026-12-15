import Binder

/// `android.app.prediction.AppTargetEvent`: something the user did to a
/// predicted app.
///
/// Matches `AppTargetEvent.writeToParcel`, unchanged from Android 11 through
/// 16: the target as `writeParcelable` writes an ``AppTarget``, the location
/// as a string, then the action as an `int32`.
public struct AppTargetEvent: BinderParcelable, Equatable, Sendable {

    public var target: AppTarget?

    /// Where the target was shown.
    public var launchLocation: String?

    /// `AppTargetEvent.ACTION_*`, such as `ACTION_LAUNCH` (`1`).
    public var action: Int32

    public init(target: AppTarget?, launchLocation: String? = nil, action: Int32) {
        self.target = target
        self.launchLocation = launchLocation
        self.action = action
    }

    public init(from reader: inout Parcel.Reader) throws {
        target = try reader.readParcelable(AppTarget.self)
        launchLocation = try reader.readString()
        action = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(target)
        parcel.appendOptionalString(launchLocation)
        parcel.append(action)
    }
}
