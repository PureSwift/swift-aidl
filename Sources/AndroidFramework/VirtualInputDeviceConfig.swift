import Binder

/// `android.hardware.input.VirtualInputDeviceConfig`: what every virtual input
/// device is made with.
///
/// Matches `VirtualInputDeviceConfig.writeToParcel`, unchanged from Android 14,
/// which added it, through 16. Java's class is abstract, so this is only
/// written as the start of one of the configurations below.
public struct VirtualInputDeviceConfig: BinderParcelable, Hashable, Sendable {

    public var vendorId: Int32
    public var productId: Int32

    /// The display that the device acts on. Java needs one to make a device.
    public var associatedDisplayId: Int32

    /// Java allows no two devices of the same name, and fewer than 80 bytes.
    public var name: String

    public init(name: String, vendorId: Int32 = 0, productId: Int32 = 0, associatedDisplayId: Int32) {
        self.name = name
        self.vendorId = vendorId
        self.productId = productId
        self.associatedDisplayId = associatedDisplayId
    }

    public init(from reader: inout Parcel.Reader) throws {
        vendorId = try reader.readInt32()
        productId = try reader.readInt32()
        associatedDisplayId = try reader.readInt32()
        // Java fails on null from Android 15.
        guard let name = try reader.readString8() else { throw ParcelError.invalidLength(-1) }
        self.name = name
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(vendorId)
        parcel.append(productId)
        parcel.append(associatedDisplayId)
        parcel.appendString8(name)
    }
}

/// `android.hardware.input.VirtualDpadConfig`: a virtual D-pad. Android 14 and
/// later.
public struct VirtualDpadConfig: BinderParcelable, Hashable, Sendable {

    public var device: VirtualInputDeviceConfig

    public init(device: VirtualInputDeviceConfig) {
        self.device = device
    }

    public init(from reader: inout Parcel.Reader) throws {
        device = try VirtualInputDeviceConfig(from: &reader)
    }

    public func write(to parcel: inout Parcel) throws {
        try device.write(to: &parcel)
    }
}

/// `android.hardware.input.VirtualMouseConfig`: a virtual mouse. Android 14 and
/// later.
public struct VirtualMouseConfig: BinderParcelable, Hashable, Sendable {

    public var device: VirtualInputDeviceConfig

    public init(device: VirtualInputDeviceConfig) {
        self.device = device
    }

    public init(from reader: inout Parcel.Reader) throws {
        device = try VirtualInputDeviceConfig(from: &reader)
    }

    public func write(to parcel: inout Parcel) throws {
        try device.write(to: &parcel)
    }
}

/// `android.hardware.input.VirtualRotaryEncoderConfig`: a virtual dial, such as
/// a watch's crown. Android 16 and later.
public struct VirtualRotaryEncoderConfig: BinderParcelable, Hashable, Sendable {

    public var device: VirtualInputDeviceConfig

    public init(device: VirtualInputDeviceConfig) {
        self.device = device
    }

    public init(from reader: inout Parcel.Reader) throws {
        device = try VirtualInputDeviceConfig(from: &reader)
    }

    public func write(to parcel: inout Parcel) throws {
        try device.write(to: &parcel)
    }
}

/// `android.hardware.input.VirtualKeyboardConfig`: a virtual keyboard, and its
/// layout. Android 14 and later.
public struct VirtualKeyboardConfig: BinderParcelable, Hashable, Sendable {

    public var device: VirtualInputDeviceConfig

    /// A BCP 47 tag with a language and a country.
    public var languageTag: String?

    /// Such as `qwerty` or `azerty`.
    public var layoutType: String?

    public init(device: VirtualInputDeviceConfig, languageTag: String = "en-Latn-US", layoutType: String = "qwerty") {
        self.device = device
        self.languageTag = languageTag
        self.layoutType = layoutType
    }

    public init(from reader: inout Parcel.Reader) throws {
        device = try VirtualInputDeviceConfig(from: &reader)
        languageTag = try reader.readString8()
        layoutType = try reader.readString8()
    }

    public func write(to parcel: inout Parcel) throws {
        try device.write(to: &parcel)
        parcel.appendString8(languageTag)
        parcel.appendString8(layoutType)
    }
}

/// `android.hardware.input.VirtualNavigationTouchpadConfig`: a virtual touchpad
/// that moves focus. Android 14 and later.
///
/// The height is written before the width, unlike in
/// ``VirtualTouchscreenConfig`` and ``VirtualStylusConfig``.
public struct VirtualNavigationTouchpadConfig: BinderParcelable, Hashable, Sendable {

    public var device: VirtualInputDeviceConfig
    public var width: Int32
    public var height: Int32

    public init(device: VirtualInputDeviceConfig, width: Int32, height: Int32) {
        self.device = device
        self.width = width
        self.height = height
    }

    public init(from reader: inout Parcel.Reader) throws {
        device = try VirtualInputDeviceConfig(from: &reader)
        height = try reader.readInt32()
        width = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try device.write(to: &parcel)
        parcel.append(height)
        parcel.append(width)
    }
}

/// `android.hardware.input.VirtualTouchscreenConfig`: a virtual touchscreen,
/// with the size its events are in. Android 14 and later.
public struct VirtualTouchscreenConfig: BinderParcelable, Hashable, Sendable {

    public var device: VirtualInputDeviceConfig
    public var width: Int32
    public var height: Int32

    public init(device: VirtualInputDeviceConfig, width: Int32, height: Int32) {
        self.device = device
        self.width = width
        self.height = height
    }

    public init(from reader: inout Parcel.Reader) throws {
        device = try VirtualInputDeviceConfig(from: &reader)
        width = try reader.readInt32()
        height = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try device.write(to: &parcel)
        parcel.append(width)
        parcel.append(height)
    }
}

/// `android.hardware.input.VirtualStylusConfig`: a virtual stylus, with the
/// size its events are in. Android 15 and later.
public struct VirtualStylusConfig: BinderParcelable, Hashable, Sendable {

    public var device: VirtualInputDeviceConfig
    public var width: Int32
    public var height: Int32

    public init(device: VirtualInputDeviceConfig, width: Int32, height: Int32) {
        self.device = device
        self.width = width
        self.height = height
    }

    public init(from reader: inout Parcel.Reader) throws {
        device = try VirtualInputDeviceConfig(from: &reader)
        width = try reader.readInt32()
        height = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        try device.write(to: &parcel)
        parcel.append(width)
        parcel.append(height)
    }
}
