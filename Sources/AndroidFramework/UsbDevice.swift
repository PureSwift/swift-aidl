import Binder

/// `android.hardware.usb.UsbDevice`: a USB device attached while the Android
/// device is the host.
///
/// Matches `UsbDevice.writeToParcel`, the same from Android 11 through 16:
/// the name, IDs and class as `String16`s and integers, the binder of the
/// `IUsbSerialReader` the system hosts for reading the serial number, the
/// configurations by Java class name, then the audio, MIDI and video
/// capabilities.
public struct UsbDevice: BinderParcelable, Sendable {

    /// The device's path, such as `"/dev/bus/usb/001/002"`.
    public var name: String?

    public var vendorId: Int32
    public var productId: Int32

    /// `UsbConstants.USB_CLASS_*`.
    public var deviceClass: Int32 = 0
    public var deviceSubclass: Int32 = 0
    public var deviceProtocol: Int32 = 0

    public var manufacturerName: String?
    public var productName: String?

    /// The USB version, such as `"2.0"`.
    public var version: String?

    /// The `android.hardware.usb.IUsbSerialReader` for the serial number,
    /// which needs permission to use.
    public var serialNumberReader: (any IBinder)?

    public var configurations: [UsbConfiguration] = []

    public var hasAudioPlayback = false
    public var hasAudioCapture = false
    public var hasMidi = false
    public var hasVideoPlayback = false
    public var hasVideoCapture = false

    public init(name: String?, vendorId: Int32, productId: Int32) {
        self.name = name
        self.vendorId = vendorId
        self.productId = productId
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(name: try reader.readString(), vendorId: try reader.readInt32(), productId: try reader.readInt32())
        deviceClass = try reader.readInt32()
        deviceSubclass = try reader.readInt32()
        deviceProtocol = try reader.readInt32()
        manufacturerName = try reader.readString()
        productName = try reader.readString()
        version = try reader.readString()
        serialNumberReader = try reader.readStrongBinder()
        configurations = try reader.readParcelableArray(UsbConfiguration.self) ?? []
        hasAudioPlayback = try reader.readInt32() == 1
        hasAudioCapture = try reader.readInt32() == 1
        hasMidi = try reader.readInt32() == 1
        hasVideoPlayback = try reader.readInt32() == 1
        hasVideoCapture = try reader.readInt32() == 1
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(name)
        parcel.append(vendorId)
        parcel.append(productId)
        parcel.append(deviceClass)
        parcel.append(deviceSubclass)
        parcel.append(deviceProtocol)
        parcel.appendOptionalString(manufacturerName)
        parcel.appendOptionalString(productName)
        parcel.appendOptionalString(version)
        parcel.appendStrongBinder(serialNumberReader)
        try parcel.appendParcelableArray(configurations)
        parcel.append(hasAudioPlayback)
        parcel.append(hasAudioCapture)
        parcel.append(hasMidi)
        parcel.append(hasVideoPlayback)
        parcel.append(hasVideoCapture)
    }
}

extension UsbDevice: Equatable {

    /// Equal when every field is, and the serial readers are the same object.
    public static func == (lhs: UsbDevice, rhs: UsbDevice) -> Bool {
        lhs.name == rhs.name && lhs.vendorId == rhs.vendorId && lhs.productId == rhs.productId
            && lhs.deviceClass == rhs.deviceClass && lhs.deviceSubclass == rhs.deviceSubclass
            && lhs.deviceProtocol == rhs.deviceProtocol && lhs.manufacturerName == rhs.manufacturerName
            && lhs.productName == rhs.productName && lhs.version == rhs.version
            && lhs.serialNumberReader.map(ObjectIdentifier.init) == rhs.serialNumberReader.map(ObjectIdentifier.init)
            && lhs.configurations == rhs.configurations && lhs.hasAudioPlayback == rhs.hasAudioPlayback
            && lhs.hasAudioCapture == rhs.hasAudioCapture && lhs.hasMidi == rhs.hasMidi
            && lhs.hasVideoPlayback == rhs.hasVideoPlayback && lhs.hasVideoCapture == rhs.hasVideoCapture
    }
}

/// `android.hardware.usb.UsbConfiguration`: one configuration of a
/// ``UsbDevice``.
///
/// Matches `UsbConfiguration.writeToParcel`: the ID, the name as a
/// `String16`, the attributes and maximum power, then the interfaces by Java
/// class name.
public struct UsbConfiguration: BinderParcelable, Hashable, Sendable {

    public var id: Int32
    public var name: String?

    /// The `bmAttributes` bits, such as `0x40` for self-powered.
    public var attributes: Int32

    /// The maximum power the configuration draws, in the device's units of
    /// 2 mA (USB 2) or 8 mA (USB 3).
    public var maxPower: Int32

    public var interfaces: [UsbInterface]

    public init(id: Int32, name: String? = nil, attributes: Int32 = 0, maxPower: Int32 = 0, interfaces: [UsbInterface] = []) {
        self.id = id
        self.name = name
        self.attributes = attributes
        self.maxPower = maxPower
        self.interfaces = interfaces
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            id: try reader.readInt32(), name: try reader.readString(), attributes: try reader.readInt32(),
            maxPower: try reader.readInt32(), interfaces: try reader.readParcelableArray(UsbInterface.self) ?? []
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        parcel.appendOptionalString(name)
        parcel.append(attributes)
        parcel.append(maxPower)
        try parcel.appendParcelableArray(interfaces)
    }
}

/// `android.hardware.usb.UsbInterface`: an interface of a
/// ``UsbConfiguration``.
///
/// Matches `UsbInterface.writeToParcel`: the ID, alternate setting, the name
/// as a `String16`, the class, subclass and protocol, then the endpoints by
/// Java class name.
public struct UsbInterface: BinderParcelable, Hashable, Sendable {

    public var id: Int32
    public var alternateSetting: Int32
    public var name: String?

    /// `UsbConstants.USB_CLASS_*`.
    public var interfaceClass: Int32
    public var interfaceSubclass: Int32
    public var interfaceProtocol: Int32

    public var endpoints: [UsbEndpoint]

    public init(
        id: Int32, alternateSetting: Int32 = 0, name: String? = nil, interfaceClass: Int32,
        interfaceSubclass: Int32 = 0, interfaceProtocol: Int32 = 0, endpoints: [UsbEndpoint] = []
    ) {
        self.id = id
        self.alternateSetting = alternateSetting
        self.name = name
        self.interfaceClass = interfaceClass
        self.interfaceSubclass = interfaceSubclass
        self.interfaceProtocol = interfaceProtocol
        self.endpoints = endpoints
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            id: try reader.readInt32(), alternateSetting: try reader.readInt32(), name: try reader.readString(),
            interfaceClass: try reader.readInt32(), interfaceSubclass: try reader.readInt32(),
            interfaceProtocol: try reader.readInt32(), endpoints: try reader.readParcelableArray(UsbEndpoint.self) ?? []
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        parcel.append(alternateSetting)
        parcel.appendOptionalString(name)
        parcel.append(interfaceClass)
        parcel.append(interfaceSubclass)
        parcel.append(interfaceProtocol)
        try parcel.appendParcelableArray(endpoints)
    }
}

/// `android.hardware.usb.UsbEndpoint`: an endpoint of a ``UsbInterface``.
///
/// Matches `UsbEndpoint.writeToParcel`: the address, attributes, maximum
/// packet size and interval.
public struct UsbEndpoint: BinderParcelable, Hashable, Sendable {

    /// The `bEndpointAddress`: the number, with `0x80` set for input.
    public var address: Int32

    /// The `bmAttributes`: the transfer type in the low two bits.
    public var attributes: Int32

    public var maxPacketSize: Int32
    public var interval: Int32

    public init(address: Int32, attributes: Int32, maxPacketSize: Int32, interval: Int32 = 0) {
        self.address = address
        self.attributes = attributes
        self.maxPacketSize = maxPacketSize
        self.interval = interval
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            address: try reader.readInt32(), attributes: try reader.readInt32(),
            maxPacketSize: try reader.readInt32(), interval: try reader.readInt32()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(address)
        parcel.append(attributes)
        parcel.append(maxPacketSize)
        parcel.append(interval)
    }
}
