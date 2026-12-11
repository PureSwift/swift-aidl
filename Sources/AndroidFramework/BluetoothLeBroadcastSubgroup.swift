import Binder

/// `android.bluetooth.BluetoothLeBroadcastSubgroup`: a group of channels of
/// an LE Audio broadcast sharing a codec. Android 13 added it.
///
/// Matches `BluetoothLeBroadcastSubgroup.writeToParcel`, unchanged from
/// Android 13 through 16: the codec ID, the codec configuration and content
/// metadata, then the channels.
public struct BluetoothLeBroadcastSubgroup: BinderParcelable, Hashable, Sendable {

    /// The 40-bit codec ID: coding format, company ID and vendor codec ID.
    public var codecId: Int64
    public var codecSpecificConfig: BluetoothLeAudioCodecConfigMetadata?
    public var contentMetadata: BluetoothLeAudioContentMetadata?
    public var channels: [BluetoothLeBroadcastChannel]

    public init(
        codecId: Int64, codecSpecificConfig: BluetoothLeAudioCodecConfigMetadata?,
        contentMetadata: BluetoothLeAudioContentMetadata?, channels: [BluetoothLeBroadcastChannel]
    ) {
        self.codecId = codecId
        self.codecSpecificConfig = codecSpecificConfig
        self.contentMetadata = contentMetadata
        self.channels = channels
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            codecId: try reader.readInt64(),
            codecSpecificConfig: try reader.readPresent(BluetoothLeAudioCodecConfigMetadata.self),
            contentMetadata: try reader.readPresent(BluetoothLeAudioContentMetadata.self),
            channels: try reader.readTypedArray(BluetoothLeBroadcastChannel.self) ?? []
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(codecId)
        try parcel.appendPresent(codecSpecificConfig)
        try parcel.appendPresent(contentMetadata)
        try parcel.appendTypedArray(channels)
    }
}
