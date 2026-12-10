import Binder

/// `android.hardware.usb.UsbAccessory`: a USB accessory attached to the device
/// in accessory mode.
///
/// Matches `UsbAccessory.writeToParcel`: the manufacturer, model,
/// description, version and URI as `String16`s, then the binder of the
/// `IUsbSerialReader` the system hosts for reading the serial number, which
/// needs permission to use.
public struct UsbAccessory: BinderParcelable, Sendable {

    public var manufacturer: String?
    public var model: String?
    public var description: String?
    public var version: String?
    public var uri: String?

    /// The `android.hardware.usb.IUsbSerialReader` for the serial number.
    public var serialNumberReader: (any IBinder)?

    public init(
        manufacturer: String?, model: String?, description: String? = nil, version: String? = nil,
        uri: String? = nil, serialNumberReader: (any IBinder)? = nil
    ) {
        self.manufacturer = manufacturer
        self.model = model
        self.description = description
        self.version = version
        self.uri = uri
        self.serialNumberReader = serialNumberReader
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            manufacturer: try reader.readString(), model: try reader.readString(),
            description: try reader.readString(), version: try reader.readString(), uri: try reader.readString(),
            serialNumberReader: try reader.readStrongBinder()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        for string in [manufacturer, model, description, version, uri] {
            if let string { parcel.append(string) } else { parcel.appendNullString() }
        }
        parcel.appendStrongBinder(serialNumberReader)
    }
}

extension UsbAccessory: Equatable {

    /// Equal when the strings are, and the serial readers are the same object.
    public static func == (lhs: UsbAccessory, rhs: UsbAccessory) -> Bool {
        lhs.manufacturer == rhs.manufacturer && lhs.model == rhs.model && lhs.description == rhs.description
            && lhs.version == rhs.version && lhs.uri == rhs.uri
            && lhs.serialNumberReader.map(ObjectIdentifier.init) == rhs.serialNumberReader.map(ObjectIdentifier.init)
    }
}
