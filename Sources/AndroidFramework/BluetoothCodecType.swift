import Binder

/// `android.bluetooth.BluetoothCodecType`: a Bluetooth A2DP codec.
///
/// Matches `BluetoothCodecType.writeToParcel`, unchanged from Android 15,
/// which added it, through 16.
public struct BluetoothCodecType: BinderParcelable, Hashable, Sendable {

    /// `BluetoothCodecConfig.SOURCE_CODEC_TYPE_*`, or another number for a
    /// codec that Java does not name.
    public var nativeCodecType: Int32

    /// `CODEC_ID_*`. Android 16 keeps only the low 32 bits.
    public var codecId: Int64

    public var codecName: String?

    public init(nativeCodecType: Int32, codecId: Int64, codecName: String?) {
        self.nativeCodecType = nativeCodecType
        self.codecId = codecId
        self.codecName = codecName
    }

    public init(from reader: inout Parcel.Reader) throws {
        nativeCodecType = try reader.readInt32()
        codecId = try reader.readInt64()
        codecName = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(nativeCodecType)
        parcel.append(codecId)
        parcel.appendOptionalString(codecName)
    }
}
