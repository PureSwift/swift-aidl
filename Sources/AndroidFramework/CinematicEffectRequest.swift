import Binder

/// `android.app.wallpapereffectsgeneration.CinematicEffectRequest`: a
/// wallpaper to turn into a 3D scene. Added in Android 13.
///
/// Matches `CinematicEffectRequest.writeToParcel`, unchanged from Android 13
/// through 16: the task id as a string, then the ``Bitmap`` in place.
public struct CinematicEffectRequest: BinderParcelable, Equatable, Sendable {

    public var taskId: String?
    public var bitmap: Bitmap

    public init(taskId: String?, bitmap: Bitmap) {
        self.taskId = taskId
        self.bitmap = bitmap
    }

    public init(from reader: inout Parcel.Reader) throws {
        taskId = try reader.readString()
        bitmap = try Bitmap(from: &reader)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(taskId)
        try bitmap.write(to: &parcel)
    }
}
