import Binder

/// `android.app.wallpapereffectsgeneration.TexturedMesh`: a mesh and the image
/// that covers it. Added in Android 13.
///
/// Matches `TexturedMesh.writeToParcel`, unchanged from Android 13 through 16:
/// the two layouts as `int32`s, the ``Bitmap`` with `writeTypedObject`, then,
/// with `writeBlob`, a parcel of its own holding the indices with
/// `writeIntArray` and the vertices with `writeFloatArray`.
public struct TexturedMesh: BinderParcelable, Equatable, Sendable {

    /// `INDICES_LAYOUT_TRIANGLES` (`1`): each three indices are a triangle.
    public var indicesLayoutType: Int32

    /// `VERTICES_LAYOUT_POSITION3_UV2` (`1`): each vertex is x, y, z, u and v.
    public var verticesLayoutType: Int32
    public var bitmap: Bitmap?
    public var indices: [Int32]?
    public var vertices: [Float]?

    public init(
        indicesLayoutType: Int32 = 1, verticesLayoutType: Int32 = 1, bitmap: Bitmap?, indices: [Int32]?,
        vertices: [Float]?
    ) {
        self.indicesLayoutType = indicesLayoutType
        self.verticesLayoutType = verticesLayoutType
        self.bitmap = bitmap
        self.indices = indices
        self.vertices = vertices
    }

    public init(from reader: inout Parcel.Reader) throws {
        indicesLayoutType = try reader.readInt32()
        verticesLayoutType = try reader.readInt32()
        bitmap = try reader.readPresent(Bitmap.self)
        var data = Parcel()
        data.appendRaw(try reader.readBlob())
        var mesh = data.reader()
        indices = try mesh.readInt32Array()
        vertices = try mesh.readFloatArray()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(indicesLayoutType)
        parcel.append(verticesLayoutType)
        try parcel.appendPresent(bitmap)
        var data = Parcel()
        data.appendInt32Array(indices)
        data.appendFloatArray(vertices)
        parcel.appendBlob(data.bytes)
    }
}
