import Binder

/// `android.bluetooth.BluetoothLeBroadcastChannel`: one channel (BIS) of an
/// LE Audio broadcast subgroup. Android 13 added it.
///
/// Matches `BluetoothLeBroadcastChannel.writeToParcel`, unchanged from Android
/// 13 through 16: whether it is selected, its index, then its codec metadata.
public struct BluetoothLeBroadcastChannel: BinderParcelable, Hashable, Sendable {

    public var isSelected: Bool
    public var channelIndex: Int32
    public var codecMetadata: BluetoothLeAudioCodecConfigMetadata?

    public init(isSelected: Bool = false, channelIndex: Int32, codecMetadata: BluetoothLeAudioCodecConfigMetadata?) {
        self.isSelected = isSelected
        self.channelIndex = channelIndex
        self.codecMetadata = codecMetadata
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            isSelected: try reader.readBool(), channelIndex: try reader.readInt32(),
            codecMetadata: try reader.readPresent(BluetoothLeAudioCodecConfigMetadata.self)
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(isSelected)
        parcel.append(channelIndex)
        try parcel.appendPresent(codecMetadata)
    }
}
