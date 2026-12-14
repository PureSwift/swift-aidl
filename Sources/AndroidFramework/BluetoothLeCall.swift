import Binder

/// `android.bluetooth.BluetoothLeCall`: a call, as LE Audio headsets see it.
/// Added in Android 13.
///
/// Matches `BluetoothLeCall.writeToParcel` for ``AndroidRelease/current``:
/// the UUID, as `writeParcelable` writes a ``ParcelUuid`` before Android 16
/// and in place from 16, the URI and name as strings, then the state and
/// flags as `int32`s.
public struct BluetoothLeCall: BinderParcelable, Hashable, Sendable {

    public var uuid: ParcelUuid

    /// Such as `"tel:5551234"`.
    public var uri: String?
    public var friendlyName: String?

    /// `STATE_*`, such as `STATE_ACTIVE` (`3`).
    public var state: Int32

    /// `FLAG_*` bits, such as `FLAG_OUTGOING_CALL` (`1`).
    public var callFlags: Int32

    public init(uuid: ParcelUuid, uri: String?, friendlyName: String? = nil, state: Int32, callFlags: Int32 = 0) {
        self.uuid = uuid
        self.uri = uri
        self.friendlyName = friendlyName
        self.state = state
        self.callFlags = callFlags
    }

    public init(from reader: inout Parcel.Reader) throws {
        if AndroidRelease.current >= .android16 {
            uuid = try ParcelUuid(from: &reader)
        } else {
            guard let uuid = try reader.readParcelable(ParcelUuid.self) else { throw ParcelError.invalidLength(-1) }
            self.uuid = uuid
        }
        uri = try reader.readString()
        friendlyName = try reader.readString()
        state = try reader.readInt32()
        callFlags = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        if AndroidRelease.current >= .android16 { try uuid.write(to: &parcel) } else { try parcel.appendParcelable(uuid) }
        parcel.appendOptionalString(uri)
        parcel.appendOptionalString(friendlyName)
        parcel.append(state)
        parcel.append(callFlags)
    }
}
