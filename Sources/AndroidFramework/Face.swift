import Binder

/// `android.hardware.face.Face`: an enrolled face template.
///
/// Matches `Face.writeToParcel`, unchanged from Android 11 through 16: the
/// name as a string, the biometric id as an `int32`, then the device id as
/// an `int64`.
public struct Face: BinderParcelable, Hashable, Sendable {

    /// The template's user-visible name.
    public var name: String

    /// The template's id.
    public var biometricId: Int32

    /// The sensor's device id.
    public var deviceId: Int64

    public init(name: String, biometricId: Int32, deviceId: Int64) {
        self.name = name
        self.biometricId = biometricId
        self.deviceId = deviceId
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let name = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.init(name: name, biometricId: try reader.readInt32(), deviceId: try reader.readInt64())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(name)
        parcel.append(biometricId)
        parcel.append(deviceId)
    }
}
