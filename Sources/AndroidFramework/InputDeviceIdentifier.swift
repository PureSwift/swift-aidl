import Binder

/// `android.hardware.input.InputDeviceIdentifier`: what identifies an input
/// device.
///
/// Matches `InputDeviceIdentifier.writeToParcel`, unchanged from Android 11
/// through 16: the descriptor as a string, then the vendor and product ids as
/// `int32`s.
public struct InputDeviceIdentifier: BinderParcelable, Hashable, Sendable {

    public var descriptor: String?
    public var vendorId: Int32
    public var productId: Int32

    public init(descriptor: String?, vendorId: Int32, productId: Int32) {
        self.descriptor = descriptor
        self.vendorId = vendorId
        self.productId = productId
    }

    public init(from reader: inout Parcel.Reader) throws {
        descriptor = try reader.readString()
        vendorId = try reader.readInt32()
        productId = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(descriptor)
        parcel.append(vendorId)
        parcel.append(productId)
    }
}
