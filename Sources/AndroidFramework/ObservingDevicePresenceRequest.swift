import Binder

/// `android.companion.ObservingDevicePresenceRequest`: a request to be told
/// when a device comes and goes. Added in Android 15.
///
/// Matches `ObservingDevicePresenceRequest.writeToParcel`, the same in
/// Android 15 and 16: the association id as an `int32`, then whether there
/// is a UUID, as an `int32`, and the ``ParcelUuid`` if there is.
public struct ObservingDevicePresenceRequest: BinderParcelable, Hashable, Sendable {

    /// The associated device, or `-1` when ``uuid`` says which.
    public var associationId: Int32
    public var uuid: ParcelUuid?

    public init(associationId: Int32 = -1, uuid: ParcelUuid? = nil) {
        self.associationId = associationId
        self.uuid = uuid
    }

    public init(from reader: inout Parcel.Reader) throws {
        associationId = try reader.readInt32()
        uuid = try reader.readPresent(ParcelUuid.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(associationId)
        try parcel.appendPresent(uuid)
    }
}
