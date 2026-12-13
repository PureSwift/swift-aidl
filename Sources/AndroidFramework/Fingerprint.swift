import Binder

/// `android.hardware.fingerprint.Fingerprint`: an enrolled fingerprint.
///
/// Matches `Fingerprint.writeToParcel`, unchanged from Android 11 through
/// 16: the name as a string, the biometric id as an `int32`, the device id
/// as an `int64`, then the group id as an `int32`.
public struct Fingerprint: BinderParcelable, Hashable, Sendable {

    /// The fingerprint's user-visible name.
    public var name: String

    /// The fingerprint's id.
    public var biometricId: Int32

    /// The sensor's device id.
    public var deviceId: Int64

    /// The id of the set of fingerprints this one belongs to.
    public var groupId: Int32

    public init(name: String, biometricId: Int32, deviceId: Int64, groupId: Int32) {
        self.name = name
        self.biometricId = biometricId
        self.deviceId = deviceId
        self.groupId = groupId
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let name = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.init(
            name: name, biometricId: try reader.readInt32(), deviceId: try reader.readInt64(),
            groupId: try reader.readInt32()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(name)
        parcel.append(biometricId)
        parcel.append(deviceId)
        parcel.append(groupId)
    }
}
