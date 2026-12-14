import Binder

/// `android.bluetooth.BluetoothLeBroadcastSettings`: how to start an LE
/// Audio broadcast. Added in Android 14.
///
/// Matches `BluetoothLeBroadcastSettings.writeToParcel` for
/// ``AndroidRelease/current``: whether it is public, the name as a string,
/// the code as a byte array, behind its own length before Android 16, the
/// metadata with `writeTypedObject`, then the subgroups with
/// `writeTypedList`.
public struct BluetoothLeBroadcastSettings: BinderParcelable, Hashable, Sendable {

    /// `BluetoothLeBroadcastSubgroupSettings`: the settings of one subgroup.
    public struct Subgroup: BinderParcelable, Hashable, Sendable {

        /// `QUALITY_STANDARD` (`0`) or `QUALITY_HIGH` (`1`).
        public var preferredQuality: Int32
        public var contentMetadata: BluetoothLeAudioContentMetadata?

        public init(preferredQuality: Int32 = 0, contentMetadata: BluetoothLeAudioContentMetadata?) {
            self.preferredQuality = preferredQuality
            self.contentMetadata = contentMetadata
        }

        public init(from reader: inout Parcel.Reader) throws {
            preferredQuality = try reader.readInt32()
            contentMetadata = try reader.readPresent(BluetoothLeAudioContentMetadata.self)
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(preferredQuality)
            try parcel.appendPresent(contentMetadata)
        }
    }

    public var isPublicBroadcast: Bool
    public var broadcastName: String?

    /// What listeners need to decrypt the broadcast, from 4 to 16 bytes, or
    /// nil for one in the clear.
    public var broadcastCode: [UInt8]?
    public var publicBroadcastMetadata: BluetoothLeAudioContentMetadata?

    /// Java refuses to read settings with none.
    public var subgroupSettings: [Subgroup]

    public init(
        isPublicBroadcast: Bool = false, broadcastName: String? = nil, broadcastCode: [UInt8]? = nil,
        publicBroadcastMetadata: BluetoothLeAudioContentMetadata? = nil, subgroupSettings: [Subgroup]
    ) {
        self.isPublicBroadcast = isPublicBroadcast
        self.broadcastName = broadcastName
        self.broadcastCode = broadcastCode
        self.publicBroadcastMetadata = publicBroadcastMetadata
        self.subgroupSettings = subgroupSettings
    }

    public init(from reader: inout Parcel.Reader) throws {
        isPublicBroadcast = try reader.readBool()
        broadcastName = try reader.readString()
        broadcastCode = AndroidRelease.current >= .android16 ? try reader.readBytes() : try reader.readLengthAndBytes()
        publicBroadcastMetadata = try reader.readPresent(BluetoothLeAudioContentMetadata.self)
        subgroupSettings = try reader.readTypedArray(Subgroup.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(isPublicBroadcast)
        parcel.appendOptionalString(broadcastName)
        parcel.appendBluetoothBytes(broadcastCode)
        try parcel.appendPresent(publicBroadcastMetadata)
        try parcel.appendTypedArray(subgroupSettings)
    }
}

extension Parcel {

    /// A byte array, behind its own length before Android 16.
    mutating func appendBluetoothBytes(_ bytes: [UInt8]?) {
        guard AndroidRelease.current >= .android16 else {
            appendLengthAndBytes(bytes)
            return
        }
        if let bytes { append(bytes: bytes) } else { appendNullBytes() }
    }
}
