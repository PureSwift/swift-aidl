import Binder

/// `android.bluetooth.BluetoothCodecStatus`: the A2DP codec in use, and those
/// that could be.
///
/// Matches `BluetoothCodecStatus.writeToParcel`, unchanged from Android 11
/// through 16.
public struct BluetoothCodecStatus: BinderParcelable, Hashable, Sendable {

    public var codecConfig: BluetoothCodecConfig?

    /// What this device supports.
    public var codecsLocalCapabilities: [BluetoothCodecConfig]?

    /// What both devices support.
    public var codecsSelectableCapabilities: [BluetoothCodecConfig]?

    public init(
        codecConfig: BluetoothCodecConfig?, codecsLocalCapabilities: [BluetoothCodecConfig]?,
        codecsSelectableCapabilities: [BluetoothCodecConfig]?
    ) {
        self.codecConfig = codecConfig
        self.codecsLocalCapabilities = codecsLocalCapabilities
        self.codecsSelectableCapabilities = codecsSelectableCapabilities
    }

    public init(from reader: inout Parcel.Reader) throws {
        codecConfig = try reader.readPresent(BluetoothCodecConfig.self)
        codecsLocalCapabilities = try reader.readTypedArray(BluetoothCodecConfig.self)
        codecsSelectableCapabilities = try reader.readTypedArray(BluetoothCodecConfig.self)
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(codecConfig)
        try parcel.appendTypedArray(codecsLocalCapabilities)
        try parcel.appendTypedArray(codecsSelectableCapabilities)
    }
}
