import Binder

/// `android.os.ExternalVibration`: a vibration that comes from an audio
/// stream.
///
/// Matches `ExternalVibration.writeToParcel`, unchanged from Android 11
/// through 16.
public struct ExternalVibration: BinderParcelable, Equatable, Sendable {

    public var uid: Int32
    public var packageName: String?

    /// `AudioAttributes.USAGE_*`.
    public var usage: Int32 = 0

    /// `AudioAttributes.CONTENT_TYPE_*`.
    public var contentType: Int32 = 0

    /// `MediaRecorder.AudioSource.*`, or `-1` for none.
    public var capturePreset: Int32 = -1

    /// `AudioAttributes.FLAG_*` bits.
    public var flags: Int32 = 0

    /// The `IExternalVibrationController` that can mute the vibration.
    @SameBinder public var controller: (any IBinder)? = nil

    /// Names the vibration.
    @SameBinder public var token: (any IBinder)? = nil

    public init(uid: Int32, packageName: String?, controller: (any IBinder)?, token: (any IBinder)?) {
        self.uid = uid
        self.packageName = packageName
        self.controller = controller
        self.token = token
    }

    public init(from reader: inout Parcel.Reader) throws {
        uid = try reader.readInt32()
        packageName = try reader.readString()
        usage = try reader.readInt32()
        contentType = try reader.readInt32()
        capturePreset = try reader.readInt32()
        flags = try reader.readInt32()
        controller = try reader.readStrongBinder()
        token = try reader.readStrongBinder()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(uid)
        parcel.appendOptionalString(packageName)
        parcel.append(usage)
        parcel.append(contentType)
        parcel.append(capturePreset)
        parcel.append(flags)
        parcel.appendStrongBinder(controller)
        parcel.appendStrongBinder(token)
    }
}
