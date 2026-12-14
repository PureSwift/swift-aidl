import Binder

/// `android.bluetooth.BluetoothLeBroadcastReceiveState`: what a device is
/// doing with an LE Audio broadcast. Added in Android 13.
///
/// Matches `BluetoothLeBroadcastReceiveState.writeToParcel` for
/// ``AndroidRelease/current``: the source id and address type as `int32`s,
/// the device with `writeTypedObject`, four `int32`s, the bad code as a byte
/// array, behind its own length before Android 16, the subgroup count as an
/// `int32`, the sync states with `writeList`, each a `VAL_LONG`, then the
/// metadata with `writeTypedList`.
public struct BluetoothLeBroadcastReceiveState: BinderParcelable, Hashable, Sendable {

    public var sourceId: Int32

    /// `BluetoothDevice.ADDRESS_TYPE_PUBLIC` (`0`) or `ADDRESS_TYPE_RANDOM` (`1`).
    public var sourceAddressType: Int32

    /// The device that broadcasts.
    public var sourceDevice: BluetoothDevice?
    public var sourceAdvertisingSid: Int32
    public var broadcastId: Int32

    /// `PA_SYNC_STATE_*`, such as `PA_SYNC_STATE_SYNCHRONIZED` (`2`).
    public var paSyncState: Int32

    /// `BIG_ENCRYPTION_STATE_*`, such as `BIG_ENCRYPTION_STATE_BAD_CODE` (`3`).
    public var bigEncryptionState: Int32

    /// The code that failed to decrypt the broadcast.
    public var badCode: [UInt8]?

    /// Java reads the low byte only.
    public var numberOfSubgroups: Int32

    /// The streams in sync, as bits, for each subgroup.
    public var bisSyncState: [Int64]?
    public var subgroupMetadata: [BluetoothLeAudioContentMetadata]?

    public init(
        sourceId: Int32, sourceAddressType: Int32, sourceDevice: BluetoothDevice?, sourceAdvertisingSid: Int32,
        broadcastId: Int32, paSyncState: Int32, bigEncryptionState: Int32, badCode: [UInt8]? = nil,
        numberOfSubgroups: Int32, bisSyncState: [Int64]?, subgroupMetadata: [BluetoothLeAudioContentMetadata]?
    ) {
        self.sourceId = sourceId
        self.sourceAddressType = sourceAddressType
        self.sourceDevice = sourceDevice
        self.sourceAdvertisingSid = sourceAdvertisingSid
        self.broadcastId = broadcastId
        self.paSyncState = paSyncState
        self.bigEncryptionState = bigEncryptionState
        self.badCode = badCode
        self.numberOfSubgroups = numberOfSubgroups
        self.bisSyncState = bisSyncState
        self.subgroupMetadata = subgroupMetadata
    }

    public init(from reader: inout Parcel.Reader) throws {
        sourceId = try reader.readInt32()
        sourceAddressType = try reader.readInt32()
        sourceDevice = try reader.readPresent(BluetoothDevice.self)
        sourceAdvertisingSid = try reader.readInt32()
        broadcastId = try reader.readInt32()
        paSyncState = try reader.readInt32()
        bigEncryptionState = try reader.readInt32()
        badCode = AndroidRelease.current >= .android16 ? try reader.readBytes() : try reader.readLengthAndBytes()
        numberOfSubgroups = try reader.readInt32()
        bisSyncState = try reader.readArray { try Bundle.Value(from: &$0) }?.map {
            guard case let .long(state) = $0 else { throw BluetoothLeBroadcastReceiveStateError.nonLongSyncState }
            return state
        }
        subgroupMetadata = try reader.readTypedArray(BluetoothLeAudioContentMetadata.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(sourceId)
        parcel.append(sourceAddressType)
        try parcel.appendPresent(sourceDevice)
        parcel.append(sourceAdvertisingSid)
        parcel.append(broadcastId)
        parcel.append(paSyncState)
        parcel.append(bigEncryptionState)
        parcel.appendBluetoothBytes(badCode)
        parcel.append(numberOfSubgroups)
        if let bisSyncState {
            parcel.append(Int32(bisSyncState.count))
            for state in bisSyncState { try Bundle.Value.long(state).write(to: &parcel) }
        } else {
            parcel.append(Int32(-1))
        }
        try parcel.appendTypedArray(subgroupMetadata)
    }
}

/// Errors reading a ``BluetoothLeBroadcastReceiveState``.
public enum BluetoothLeBroadcastReceiveStateError: Error, Equatable, Sendable {

    /// A sync state that is not a `Long`.
    case nonLongSyncState
}
