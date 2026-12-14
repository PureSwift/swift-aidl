import Binder

/// `android.bluetooth.le.AdvertisingSetParameters`: how to send a Bluetooth
/// LE advertising set.
///
/// Matches `AdvertisingSetParameters.writeToParcel` for
/// ``AndroidRelease/current``: five flags, the PHYs, interval and power, all
/// `int32`s, then the own address type from Android 13, whether it is
/// discoverable from Android 14, and the direction and peer from Android 16.
public struct AdvertisingSetParameters: BinderParcelable, Hashable, Sendable {

    public var isConnectable: Bool
    public var isScannable: Bool

    /// Use the advertising of Bluetooth 4.x.
    public var isLegacy: Bool
    public var isAnonymous: Bool
    public var includeTxPower: Bool

    /// `BluetoothDevice.PHY_LE_1M` (`1`) or `PHY_LE_CODED` (`3`).
    public var primaryPhy: Int32
    public var secondaryPhy: Int32

    /// In units of 0.625 ms, from `INTERVAL_MIN` (`160`) to `INTERVAL_MAX`
    /// (`16_777_215`).
    public var interval: Int32

    /// In dBm, from `TX_POWER_MIN` (`-127`) to `TX_POWER_MAX` (`1`).
    public var txPowerLevel: Int32

    /// `ADDRESS_TYPE_*`; `-1` leaves it to the stack. Not written before
    /// Android 13.
    public var ownAddressType: Int32

    /// Not written before Android 14.
    public var isDiscoverable: Bool

    /// Whether to advertise to ``peerAddress`` only. Not written before
    /// Android 16, like the next three.
    public var isDirected: Bool
    public var isHighDutyCycle: Bool
    public var peerAddress: String?
    public var peerAddressType: Int32

    public init(
        isConnectable: Bool = false, isScannable: Bool = false, isLegacy: Bool = false,
        isAnonymous: Bool = false, includeTxPower: Bool = false, primaryPhy: Int32 = 1, secondaryPhy: Int32 = 1,
        interval: Int32 = 160, txPowerLevel: Int32 = -7, ownAddressType: Int32 = -1,
        isDiscoverable: Bool = true, isDirected: Bool = false, isHighDutyCycle: Bool = false,
        peerAddress: String? = nil, peerAddressType: Int32 = 0
    ) {
        self.isConnectable = isConnectable
        self.isScannable = isScannable
        self.isLegacy = isLegacy
        self.isAnonymous = isAnonymous
        self.includeTxPower = includeTxPower
        self.primaryPhy = primaryPhy
        self.secondaryPhy = secondaryPhy
        self.interval = interval
        self.txPowerLevel = txPowerLevel
        self.ownAddressType = ownAddressType
        self.isDiscoverable = isDiscoverable
        self.isDirected = isDirected
        self.isHighDutyCycle = isHighDutyCycle
        self.peerAddress = peerAddress
        self.peerAddressType = peerAddressType
    }

    public init(from reader: inout Parcel.Reader) throws {
        isConnectable = try reader.readInt32() != 0
        isScannable = try reader.readInt32() != 0
        isLegacy = try reader.readInt32() != 0
        isAnonymous = try reader.readInt32() != 0
        includeTxPower = try reader.readInt32() != 0
        primaryPhy = try reader.readInt32()
        secondaryPhy = try reader.readInt32()
        interval = try reader.readInt32()
        txPowerLevel = try reader.readInt32()
        ownAddressType = AndroidRelease.current >= .android13 ? try reader.readInt32() : -1
        isDiscoverable = AndroidRelease.current >= .android14 ? try reader.readInt32() != 0 : true
        isDirected = AndroidRelease.current >= .android16 ? try reader.readBool() : false
        isHighDutyCycle = AndroidRelease.current >= .android16 ? try reader.readBool() : false
        peerAddress = AndroidRelease.current >= .android16 ? try reader.readString() : nil
        peerAddressType = AndroidRelease.current >= .android16 ? try reader.readInt32() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(isConnectable ? 1 : 0))
        parcel.append(Int32(isScannable ? 1 : 0))
        parcel.append(Int32(isLegacy ? 1 : 0))
        parcel.append(Int32(isAnonymous ? 1 : 0))
        parcel.append(Int32(includeTxPower ? 1 : 0))
        parcel.append(primaryPhy)
        parcel.append(secondaryPhy)
        parcel.append(interval)
        parcel.append(txPowerLevel)
        if AndroidRelease.current >= .android13 { parcel.append(ownAddressType) }
        if AndroidRelease.current >= .android14 { parcel.append(Int32(isDiscoverable ? 1 : 0)) }
        if AndroidRelease.current >= .android16 {
            parcel.append(isDirected)
            parcel.append(isHighDutyCycle)
            parcel.appendOptionalString(peerAddress)
            parcel.append(peerAddressType)
        }
    }
}
