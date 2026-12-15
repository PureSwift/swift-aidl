import Binder

/// `android.app.wallpapereffectsgeneration.CameraAttributes`: where the
/// camera of a cinematic wallpaper is. Added in Android 13.
///
/// Matches `CameraAttributes.writeToParcel`, unchanged from Android 13
/// through 16: six `float`s, in the order of the properties, then the two
/// anchor points with `writeFloatArray`.
public struct CameraAttributes: BinderParcelable, Hashable, Sendable {

    public var cameraOrbitYawDegrees: Float
    public var cameraOrbitPitchDegrees: Float
    public var dollyDistanceInWorldSpace: Float
    public var verticalFovDegrees: Float
    public var frustumNearInWorldSpace: Float
    public var frustumFarInWorldSpace: Float

    /// The x, y and z of the anchor in the scene.
    public var anchorPointInWorldSpace: [Float]?

    /// The u and v the anchor projects to in the output image.
    public var anchorPointInOutputUvSpace: [Float]?

    public init(
        cameraOrbitYawDegrees: Float = 0, cameraOrbitPitchDegrees: Float = 0,
        dollyDistanceInWorldSpace: Float = 0, verticalFovDegrees: Float = 0, frustumNearInWorldSpace: Float = 0,
        frustumFarInWorldSpace: Float = 0, anchorPointInWorldSpace: [Float]?,
        anchorPointInOutputUvSpace: [Float]?
    ) {
        self.cameraOrbitYawDegrees = cameraOrbitYawDegrees
        self.cameraOrbitPitchDegrees = cameraOrbitPitchDegrees
        self.dollyDistanceInWorldSpace = dollyDistanceInWorldSpace
        self.verticalFovDegrees = verticalFovDegrees
        self.frustumNearInWorldSpace = frustumNearInWorldSpace
        self.frustumFarInWorldSpace = frustumFarInWorldSpace
        self.anchorPointInWorldSpace = anchorPointInWorldSpace
        self.anchorPointInOutputUvSpace = anchorPointInOutputUvSpace
    }

    public init(from reader: inout Parcel.Reader) throws {
        cameraOrbitYawDegrees = try reader.readFloat()
        cameraOrbitPitchDegrees = try reader.readFloat()
        dollyDistanceInWorldSpace = try reader.readFloat()
        verticalFovDegrees = try reader.readFloat()
        frustumNearInWorldSpace = try reader.readFloat()
        frustumFarInWorldSpace = try reader.readFloat()
        anchorPointInWorldSpace = try reader.readFloatArray()
        anchorPointInOutputUvSpace = try reader.readFloatArray()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendFloat(cameraOrbitYawDegrees)
        parcel.appendFloat(cameraOrbitPitchDegrees)
        parcel.appendFloat(dollyDistanceInWorldSpace)
        parcel.appendFloat(verticalFovDegrees)
        parcel.appendFloat(frustumNearInWorldSpace)
        parcel.appendFloat(frustumFarInWorldSpace)
        parcel.appendFloatArray(anchorPointInWorldSpace)
        parcel.appendFloatArray(anchorPointInOutputUvSpace)
    }
}
