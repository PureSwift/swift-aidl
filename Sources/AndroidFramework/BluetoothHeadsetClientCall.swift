import Binder

/// `android.bluetooth.BluetoothHeadsetClientCall`: a call on a phone the
/// device is connected to as a hands-free unit.
///
/// Matches `BluetoothHeadsetClientCall.writeToParcel` for
/// ``AndroidRelease/current``: the device, as `writeParcelable` writes a
/// ``BluetoothDevice`` before Android 16 and inline from Android 16, the id
/// as an `int32`, the UUID as a string, the state as an `int32`, the number
/// as a string, then whether it is multiparty, outgoing and rings in band,
/// each an `int32` set when it is `1`.
public struct BluetoothHeadsetClientCall: BinderParcelable, Hashable, Sendable {

    /// `CALL_STATE_*`, such as `CALL_STATE_ACTIVE` (`0`).
    public struct State: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        public static let active = Self(rawValue: 0)
        public static let held = Self(rawValue: 1)
        public static let dialing = Self(rawValue: 2)
        public static let alerting = Self(rawValue: 3)
        public static let incoming = Self(rawValue: 4)
        public static let waiting = Self(rawValue: 5)
        public static let heldByResponseAndHold = Self(rawValue: 6)
        public static let terminated = Self(rawValue: 7)
    }

    /// The device the call is on. Java requires one from Android 16; before,
    /// `nil` stands for a null parcelable.
    public var device: BluetoothDevice?
    public var id: Int32
    public var uuid: ParcelUuid
    public var state: State
    public var number: String?
    public var isMultiParty: Bool
    public var isOutgoing: Bool
    public var isInBandRing: Bool

    public init(
        device: BluetoothDevice?, id: Int32, uuid: ParcelUuid, state: State, number: String?,
        isMultiParty: Bool = false, isOutgoing: Bool = false, isInBandRing: Bool = false
    ) {
        self.device = device
        self.id = id
        self.uuid = uuid
        self.state = state
        self.number = number
        self.isMultiParty = isMultiParty
        self.isOutgoing = isOutgoing
        self.isInBandRing = isInBandRing
    }

    public init(from reader: inout Parcel.Reader) throws {
        device =
            AndroidRelease.current >= .android16
            ? try BluetoothDevice(from: &reader) : try reader.readParcelable(BluetoothDevice.self)
        id = try reader.readInt32()
        uuid = try ParcelUuid(javaString: try reader.readString())
        state = State(rawValue: try reader.readInt32())
        number = try reader.readString()
        isMultiParty = try reader.readInt32() == 1
        isOutgoing = try reader.readInt32() == 1
        isInBandRing = try reader.readInt32() == 1
    }

    public func write(to parcel: inout Parcel) throws {
        if AndroidRelease.current >= .android16 {
            guard let device else { throw BluetoothHeadsetClientCallError.missingDevice }
            try device.write(to: &parcel)
        } else {
            try parcel.appendParcelable(device)
        }
        parcel.append(id)
        parcel.append(uuid.javaString)
        parcel.append(state.rawValue)
        parcel.appendOptionalString(number)
        for flag in [isMultiParty, isOutgoing, isInBandRing] { parcel.append(Int32(flag ? 1 : 0)) }
    }
}

/// Errors writing a ``BluetoothHeadsetClientCall``.
public enum BluetoothHeadsetClientCallError: Error, Equatable, Sendable {

    /// No device, which Android 16 writes inline and cannot leave out.
    case missingDevice
}
