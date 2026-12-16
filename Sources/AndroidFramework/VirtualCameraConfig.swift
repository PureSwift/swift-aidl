import Binder

/// `android.companion.virtual.camera.VirtualCameraConfig`: a camera for a
/// virtual device to have.
///
/// Matches `VirtualCameraConfig.writeToParcel`, unchanged from Android 15,
/// which added it, through 16: the name, the callback, the streams as a
/// `writeParcelableArray`, the sensor orientation and the lens facing.
public struct VirtualCameraConfig: BinderParcelable, Sendable {

    public var name: String?

    /// The `IVirtualCameraCallback` to ask for images.
    public var callback: (any IBinder)?

    /// The kinds of stream the camera can give. Java reads them as a set and
    /// fails if any is there twice, so repeated ones are not written.
    public var streamConfigurations: [VirtualCameraStreamConfig]

    /// How many degrees clockwise to turn images to show them upright: `0`,
    /// `90`, `180` or `270`.
    public var sensorOrientation: Int32

    /// `CameraMetadata.LENS_FACING_FRONT` (`0`) or `LENS_FACING_BACK` (`1`).
    public var lensFacing: Int32

    public init(
        name: String?, callback: (any IBinder)?, streamConfigurations: [VirtualCameraStreamConfig],
        sensorOrientation: Int32 = 0, lensFacing: Int32
    ) {
        self.name = name
        self.callback = callback
        self.streamConfigurations = streamConfigurations
        self.sensorOrientation = sensorOrientation
        self.lensFacing = lensFacing
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            name: try reader.readString8(), callback: try reader.readStrongBinder(),
            streamConfigurations: try reader.readParcelableArray(VirtualCameraStreamConfig.self) ?? [],
            sensorOrientation: try reader.readInt32(), lensFacing: try reader.readInt32()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(name)
        parcel.appendStrongBinder(callback)
        var written = Set<VirtualCameraStreamConfig>()
        try parcel.appendParcelableArray(streamConfigurations.filter { written.insert($0).inserted })
        parcel.append(sensorOrientation)
        parcel.append(lensFacing)
    }
}

extension VirtualCameraConfig: Equatable {

    /// Equal when they hold the same callback object and their fields match.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.name == rhs.name && lhs.callback === rhs.callback
            && lhs.streamConfigurations == rhs.streamConfigurations
            && lhs.sensorOrientation == rhs.sensorOrientation && lhs.lensFacing == rhs.lensFacing
    }
}

/// `android.companion.virtual.camera.VirtualCameraStreamConfig`: a kind of
/// stream a ``VirtualCameraConfig`` offers.
///
/// Matches `VirtualCameraStreamConfig.writeToParcel`, unchanged from Android
/// 15, which added it, through 16.
public struct VirtualCameraStreamConfig: JavaParcelable, Hashable {

    public static var javaClassName: String { "android.companion.virtual.camera.VirtualCameraStreamConfig" }

    public var width: Int32
    public var height: Int32

    /// `ImageFormat.*` or `PixelFormat.*`.
    public var format: Int32

    public var maximumFramesPerSecond: Int32

    public init(width: Int32, height: Int32, format: Int32, maximumFramesPerSecond: Int32) {
        self.width = width
        self.height = height
        self.format = format
        self.maximumFramesPerSecond = maximumFramesPerSecond
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            width: try reader.readInt32(), height: try reader.readInt32(), format: try reader.readInt32(),
            maximumFramesPerSecond: try reader.readInt32()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(width)
        parcel.append(height)
        parcel.append(format)
        parcel.append(maximumFramesPerSecond)
    }
}
