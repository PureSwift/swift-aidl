import Binder

/// `android.hardware.hdmi.HdmiDeviceInfo`: a device on the HDMI bus, or an
/// HDMI port.
///
/// Matches `HdmiDeviceInfo.writeToParcel` for ``AndroidRelease/current``: the
/// kind (`HDMI_DEVICE_TYPE_*`), the physical address and the port ID, each as
/// an `int32`, then the kind's own fields:
///
/// | Kind | Fields |
/// |---|---|
/// | CEC (`0`) | logical address, device type, vendor ID, power status, display name as a `String16`; the CEC version since Android 12 |
/// | MHL (`1`) | device ID, adopter ID |
/// | hardware port (`2`), inactive (`100`) | none |
public struct HdmiDeviceInfo: BinderParcelable, Hashable, Sendable {

    /// What the device is, with the fields only that kind has.
    public enum Kind: Hashable, Sendable {

        /// `HDMI_DEVICE_TYPE_CEC`: a device that speaks HDMI-CEC.
        case cec(CEC)

        /// `HDMI_DEVICE_TYPE_MHL`: a Mobile High-Definition Link device.
        case mhl(deviceId: Int32, adopterId: Int32)

        /// `HDMI_DEVICE_TYPE_HARDWARE`: an HDMI port.
        case hardwarePort

        /// `HDMI_DEVICE_TYPE_INACTIVE`: no active device. Java reads it as
        /// `INACTIVE_DEVICE`, ignoring the address and port written with it.
        case inactive
    }

    /// The fields of a CEC device.
    public struct CEC: Hashable, Sendable {

        public var logicalAddress: Int32

        /// `HdmiDeviceInfo.DEVICE_*`, such as `DEVICE_TV` (`0`).
        public var deviceType: Int32

        public var vendorId: Int32

        /// `HdmiControlManager.POWER_STATUS_*`.
        public var powerStatus: Int32

        public var displayName: String?

        /// `HdmiControlManager.HDMI_CEC_VERSION_*`. Android 11 does not send
        /// it, and reading one leaves 1.4b (`5`).
        public var cecVersion: Int32

        public init(
            logicalAddress: Int32, deviceType: Int32, vendorId: Int32 = 0xFFFFFF,
            powerStatus: Int32 = -1, displayName: String? = nil, cecVersion: Int32 = 5
        ) {
            self.logicalAddress = logicalAddress
            self.deviceType = deviceType
            self.vendorId = vendorId
            self.powerStatus = powerStatus
            self.displayName = displayName
            self.cecVersion = cecVersion
        }
    }

    public var kind: Kind

    /// The device's HDMI physical address, such as `0x1000` for 1.0.0.0.
    public var physicalAddress: Int32

    /// The ID of the port the device is behind.
    public var portId: Int32

    public init(kind: Kind, physicalAddress: Int32, portId: Int32) {
        self.kind = kind
        self.physicalAddress = physicalAddress
        self.portId = portId
    }

    /// The value Java's `INACTIVE_DEVICE` writes.
    public static let inactive = HdmiDeviceInfo(kind: .inactive, physicalAddress: 0xFFFF, portId: -1)

    public init(from reader: inout Parcel.Reader) throws {
        let type = try reader.readInt32()
        let physicalAddress = try reader.readInt32()
        let portId = try reader.readInt32()
        switch type {
        case 0:
            var cec = CEC(
                logicalAddress: try reader.readInt32(), deviceType: try reader.readInt32(),
                vendorId: try reader.readInt32(), powerStatus: try reader.readInt32(),
                displayName: try reader.readString()
            )
            if AndroidRelease.current >= .android12 { cec.cecVersion = try reader.readInt32() }
            self.init(kind: .cec(cec), physicalAddress: physicalAddress, portId: portId)
        case 1:
            let deviceId = try reader.readInt32()
            let adopterId = try reader.readInt32()
            self.init(kind: .mhl(deviceId: deviceId, adopterId: adopterId), physicalAddress: physicalAddress, portId: portId)
        case 2:
            self.init(kind: .hardwarePort, physicalAddress: physicalAddress, portId: portId)
        case 100:
            self = .inactive
        default:
            // Java's creator returns null.
            throw HdmiDeviceInfoError.unknownType(type)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let type: Int32 =
            switch kind {
            case .cec: 0
            case .mhl: 1
            case .hardwarePort: 2
            case .inactive: 100
            }
        parcel.append(type)
        parcel.append(physicalAddress)
        parcel.append(portId)
        switch kind {
        case let .cec(cec):
            parcel.append(cec.logicalAddress)
            parcel.append(cec.deviceType)
            parcel.append(cec.vendorId)
            parcel.append(cec.powerStatus)
            parcel.appendOptionalString(cec.displayName)
            if AndroidRelease.current >= .android12 { parcel.append(cec.cecVersion) }
        case let .mhl(deviceId, adopterId):
            parcel.append(deviceId)
            parcel.append(adopterId)
        case .hardwarePort, .inactive:
            break
        }
    }
}

/// Errors reading an ``HdmiDeviceInfo``.
public enum HdmiDeviceInfoError: Error, Equatable, Sendable {

    /// A kind Java's creator does not know, for which it returns null.
    case unknownType(Int32)
}
