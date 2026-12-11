import Binder

/// `android.bluetooth.BluetoothLeBroadcastMetadata`: an LE Audio broadcast
/// source, as a broadcast assistant sees it. Android 13 added it.
///
/// Matches `BluetoothLeBroadcastMetadata.writeToParcel` for
/// ``AndroidRelease/current``:
///
/// | Android | Changes |
/// |---|---|
/// | 13 | address type, source device, advertising SID, broadcast ID, PA sync interval, encrypted, broadcast code, presentation delay, subgroups |
/// | 14 | adds whether it is public, its name, the audio quality and the public broadcast metadata |
/// | 15 | adds the RSSI |
///
/// The source device is written behind a marker of its own and then as a
/// typed object, so it carries two markers. The broadcast code is written as
/// its length and then a byte array, so it carries its length twice. Java's
/// reader on Android 13 and 14 skips the byte array for an empty code, which
/// its own writer still wrote; this follows the writer.
public struct BluetoothLeBroadcastMetadata: BinderParcelable, Hashable, Sendable {

    /// `BluetoothDevice.ADDRESS_TYPE_*`.
    public var sourceAddressType: Int32
    public var sourceDevice: BluetoothDevice?
    public var sourceAdvertisingSid: Int32 = 0
    public var broadcastId: Int32
    public var paSyncInterval: Int32 = 0
    public var isEncrypted: Bool = false

    /// Up to 16 bytes.
    public var broadcastCode: [UInt8]?
    public var presentationDelayMicros: Int32 = 0
    public var subgroups: [BluetoothLeBroadcastSubgroup] = []

    /// Android 14 added it, as it did the next three.
    public var isPublicBroadcast: Bool = false
    public var broadcastName: String?

    /// `AUDIO_CONFIG_QUALITY_*` bits.
    public var audioConfigQuality: Int32 = 0
    public var publicBroadcastMetadata: BluetoothLeAudioContentMetadata?

    /// In dBm, `127` when unknown. Android 15 added it.
    public var rssi: Int32 = 127

    public init(sourceDevice: BluetoothDevice?, sourceAddressType: Int32 = 0, broadcastId: Int32) {
        self.sourceDevice = sourceDevice
        self.sourceAddressType = sourceAddressType
        self.broadcastId = broadcastId
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        let addressType = try reader.readInt32()
        let device = try reader.readInt32() == 1 ? try reader.readPresent(BluetoothDevice.self) : nil
        self.init(sourceDevice: device, sourceAddressType: addressType, broadcastId: 0)
        sourceAdvertisingSid = try reader.readInt32()
        broadcastId = try reader.readInt32()
        paSyncInterval = try reader.readInt32()
        isEncrypted = try reader.readBool()
        broadcastCode = try reader.readLengthAndBytes()
        presentationDelayMicros = try reader.readInt32()
        subgroups = try reader.readTypedArray(BluetoothLeBroadcastSubgroup.self) ?? []
        guard release >= .android14 else { return }
        isPublicBroadcast = try reader.readBool()
        broadcastName = try reader.readString()
        audioConfigQuality = try reader.readInt32()
        publicBroadcastMetadata = try reader.readPresent(BluetoothLeAudioContentMetadata.self)
        if release >= .android15 { rssi = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(sourceAddressType)
        if let sourceDevice {
            parcel.append(Int32(1))
            try parcel.appendPresent(sourceDevice)
        } else {
            parcel.append(Int32(0))
        }
        parcel.append(sourceAdvertisingSid)
        parcel.append(broadcastId)
        parcel.append(paSyncInterval)
        parcel.append(isEncrypted)
        parcel.appendLengthAndBytes(broadcastCode)
        parcel.append(presentationDelayMicros)
        try parcel.appendTypedArray(subgroups)
        guard release >= .android14 else { return }
        parcel.append(isPublicBroadcast)
        parcel.appendOptionalString(broadcastName)
        parcel.append(audioConfigQuality)
        try parcel.appendPresent(publicBroadcastMetadata)
        if release >= .android15 { parcel.append(rssi) }
    }
}
