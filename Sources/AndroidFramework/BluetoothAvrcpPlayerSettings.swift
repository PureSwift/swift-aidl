import Binder

/// `android.bluetooth.BluetoothAvrcpPlayerSettings`: the settings of a
/// remote media player, such as shuffle.
///
/// Matches `BluetoothAvrcpPlayerSettings.writeToParcel`, unchanged from
/// Android 11 through 16: the supported settings, a count, then each
/// setting and its value, all `int32`s.
public struct BluetoothAvrcpPlayerSettings: BinderParcelable, Hashable, Sendable {

    /// `SETTING_*` bits, such as `SETTING_SHUFFLE` (`4`).
    public var settings: Int32

    /// `STATE_*` by `SETTING_*`. Written in order of setting, as Java's
    /// `HashMap` keeps small keys.
    public var values: [Int32: Int32]

    public init(settings: Int32, values: [Int32: Int32] = [:]) {
        self.settings = settings
        self.values = values
    }

    public init(from reader: inout Parcel.Reader) throws {
        settings = try reader.readInt32()
        let pairs = try reader.readArray { (try $0.readInt32(), try $0.readInt32()) } ?? []
        values = Dictionary(pairs, uniquingKeysWith: { _, last in last })
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(settings)
        parcel.append(Int32(values.count))
        for (setting, value) in values.sorted(by: { $0.key < $1.key }) {
            parcel.append(setting)
            parcel.append(value)
        }
    }
}
