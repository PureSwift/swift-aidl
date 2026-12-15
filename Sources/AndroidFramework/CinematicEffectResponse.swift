import Binder

/// `android.app.wallpapereffectsgeneration.CinematicEffectResponse`: a
/// wallpaper turned into a 3D scene. Added in Android 13.
///
/// Matches `CinematicEffectResponse.writeToParcel`, unchanged from Android 13
/// through 16: the status as an `int32`, the task id as a string, the content
/// type as an `int32`, the meshes with `writeTypedList`, then the two key
/// frames with `writeTypedObject`.
public struct CinematicEffectResponse: BinderParcelable, Equatable, Sendable {

    /// `CINEMATIC_EFFECT_STATUS_*`, such as `CINEMATIC_EFFECT_STATUS_OK`
    /// (`1`).
    public var statusCode: Int32

    /// The ``CinematicEffectRequest/taskId`` this answers.
    public var taskId: String?

    /// `IMAGE_CONTENT_TYPE_*`, such as `IMAGE_CONTENT_TYPE_LANDSCAPE` (`2`).
    public var imageContentType: Int32
    public var texturedMeshes: [TexturedMesh]?
    public var startKeyFrame: CameraAttributes?
    public var endKeyFrame: CameraAttributes?

    public init(
        statusCode: Int32, taskId: String?, imageContentType: Int32 = 0, texturedMeshes: [TexturedMesh]? = [],
        startKeyFrame: CameraAttributes? = nil, endKeyFrame: CameraAttributes? = nil
    ) {
        self.statusCode = statusCode
        self.taskId = taskId
        self.imageContentType = imageContentType
        self.texturedMeshes = texturedMeshes
        self.startKeyFrame = startKeyFrame
        self.endKeyFrame = endKeyFrame
    }

    public init(from reader: inout Parcel.Reader) throws {
        statusCode = try reader.readInt32()
        taskId = try reader.readString()
        imageContentType = try reader.readInt32()
        texturedMeshes = try reader.readTypedArray(TexturedMesh.self)
        startKeyFrame = try reader.readPresent(CameraAttributes.self)
        endKeyFrame = try reader.readPresent(CameraAttributes.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(statusCode)
        parcel.appendOptionalString(taskId)
        parcel.append(imageContentType)
        try parcel.appendTypedArray(texturedMeshes)
        try parcel.appendPresent(startKeyFrame)
        try parcel.appendPresent(endKeyFrame)
    }
}
