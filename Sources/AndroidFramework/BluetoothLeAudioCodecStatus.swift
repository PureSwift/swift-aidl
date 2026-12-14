import Binder

/// `android.bluetooth.BluetoothLeAudioCodecStatus`: the codecs an LE Audio
/// group uses, and those it could. Added in Android 13.
///
/// Matches `BluetoothLeAudioCodecStatus.writeToParcel`, unchanged from
/// Android 13 through 16: the input and output codecs with
/// `writeTypedObject`, then four lists with `writeTypedList`.
public struct BluetoothLeAudioCodecStatus: BinderParcelable, Hashable, Sendable {

    public var inputCodecConfig: BluetoothLeAudioCodecConfig?
    public var outputCodecConfig: BluetoothLeAudioCodecConfig?

    /// What this device supports.
    public var inputCodecsLocalCapabilities: [BluetoothLeAudioCodecConfig]?
    public var outputCodecsLocalCapabilities: [BluetoothLeAudioCodecConfig]?

    /// What both this device and the group support.
    public var inputCodecsSelectableCapabilities: [BluetoothLeAudioCodecConfig]?
    public var outputCodecsSelectableCapabilities: [BluetoothLeAudioCodecConfig]?

    public init(
        inputCodecConfig: BluetoothLeAudioCodecConfig? = nil,
        outputCodecConfig: BluetoothLeAudioCodecConfig? = nil,
        inputCodecsLocalCapabilities: [BluetoothLeAudioCodecConfig]? = [],
        outputCodecsLocalCapabilities: [BluetoothLeAudioCodecConfig]? = [],
        inputCodecsSelectableCapabilities: [BluetoothLeAudioCodecConfig]? = [],
        outputCodecsSelectableCapabilities: [BluetoothLeAudioCodecConfig]? = []
    ) {
        self.inputCodecConfig = inputCodecConfig
        self.outputCodecConfig = outputCodecConfig
        self.inputCodecsLocalCapabilities = inputCodecsLocalCapabilities
        self.outputCodecsLocalCapabilities = outputCodecsLocalCapabilities
        self.inputCodecsSelectableCapabilities = inputCodecsSelectableCapabilities
        self.outputCodecsSelectableCapabilities = outputCodecsSelectableCapabilities
    }

    public init(from reader: inout Parcel.Reader) throws {
        inputCodecConfig = try reader.readPresent(BluetoothLeAudioCodecConfig.self)
        outputCodecConfig = try reader.readPresent(BluetoothLeAudioCodecConfig.self)
        inputCodecsLocalCapabilities = try reader.readTypedArray(BluetoothLeAudioCodecConfig.self)
        outputCodecsLocalCapabilities = try reader.readTypedArray(BluetoothLeAudioCodecConfig.self)
        inputCodecsSelectableCapabilities = try reader.readTypedArray(BluetoothLeAudioCodecConfig.self)
        outputCodecsSelectableCapabilities = try reader.readTypedArray(BluetoothLeAudioCodecConfig.self)
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(inputCodecConfig)
        try parcel.appendPresent(outputCodecConfig)
        try parcel.appendTypedArray(inputCodecsLocalCapabilities)
        try parcel.appendTypedArray(outputCodecsLocalCapabilities)
        try parcel.appendTypedArray(inputCodecsSelectableCapabilities)
        try parcel.appendTypedArray(outputCodecsSelectableCapabilities)
    }
}
