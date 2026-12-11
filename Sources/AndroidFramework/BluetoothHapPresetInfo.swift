import Binder

/// `android.bluetooth.BluetoothHapPresetInfo`: a preset of a hearing aid, in
/// the Bluetooth Hearing Access Profile. Android 13 added it.
///
/// Matches `BluetoothHapPresetInfo.writeToParcel`: the index, the name as a
/// `String16`, then whether it is writable and available.
public struct BluetoothHapPresetInfo: BinderParcelable, Hashable, Sendable {

    public var index: Int32
    public var name: String?
    public var isWritable: Bool
    public var isAvailable: Bool

    public init(index: Int32, name: String?, isWritable: Bool = false, isAvailable: Bool = true) {
        self.index = index
        self.name = name
        self.isWritable = isWritable
        self.isAvailable = isAvailable
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            index: try reader.readInt32(), name: try reader.readString(),
            isWritable: try reader.readBool(), isAvailable: try reader.readBool()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(index)
        parcel.appendOptionalString(name)
        parcel.append(isWritable)
        parcel.append(isAvailable)
    }
}
