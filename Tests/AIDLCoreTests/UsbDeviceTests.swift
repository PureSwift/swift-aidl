@testable import AndroidFramework
import Binder
import Testing

/// `UsbDevice` and its configurations, interfaces and endpoints, as their Java
/// `writeToParcel` writes them.
@Suite struct UsbDeviceTests {

    @Test func matchesJava() throws {
        let reader = BinderStub(descriptor: "android.hardware.usb.IUsbSerialReader")
        let endpoint = UsbEndpoint(address: 0x81, attributes: 3, maxPacketSize: 64, interval: 10)
        let interface = UsbInterface(id: 0, name: "HID", interfaceClass: 3, endpoints: [endpoint])
        var device = UsbDevice(name: "/dev/bus/usb/001/002", vendorId: 0x046D, productId: 0xC52B)
        device.manufacturerName = "Example"
        device.productName = "Receiver"
        device.version = "2.0"
        device.serialNumberReader = reader
        device.configurations = [UsbConfiguration(id: 1, attributes: 0xA0, maxPower: 49, interfaces: [interface])]
        device.hasMidi = true

        var parcel = Parcel()
        try device.write(to: &parcel)
        var expected = Parcel()
        expected.append("/dev/bus/usb/001/002")
        expected.append(Int32(0x046D)); expected.append(Int32(0xC52B))
        expected.append(Int32(0)); expected.append(Int32(0)); expected.append(Int32(0))  // class, subclass, protocol
        expected.append("Example"); expected.append("Receiver"); expected.append("2.0")
        expected.appendStrongBinder(reader)
        expected.append(Int32(1))  // one configuration
        expected.append("android.hardware.usb.UsbConfiguration")
        expected.append(Int32(1)); expected.appendNullString(); expected.append(Int32(0xA0)); expected.append(Int32(49))
        expected.append(Int32(1))  // one interface
        expected.append("android.hardware.usb.UsbInterface")
        expected.append(Int32(0)); expected.append(Int32(0)); expected.append("HID")
        expected.append(Int32(3)); expected.append(Int32(0)); expected.append(Int32(0))
        expected.append(Int32(1))  // one endpoint
        expected.append("android.hardware.usb.UsbEndpoint")
        expected.append(Int32(0x81)); expected.append(Int32(3)); expected.append(Int32(64)); expected.append(Int32(10))
        for capability: Int32 in [0, 0, 1, 0, 0] { expected.append(capability) }
        #expect(parcel.bytes == expected.bytes)

        var parcelReader = parcel.reader()
        #expect(try UsbDevice(from: &parcelReader) == device)
        #expect(parcelReader.isAtEnd)
    }

    @Test func readsNullArraysAsEmpty() throws {
        var parcel = Parcel()
        parcel.append(Int32(2)); parcel.appendNullString(); parcel.append(Int32(0)); parcel.append(Int32(0))
        parcel.append(Int32(-1))  // null interfaces
        var reader = parcel.reader()
        #expect(try UsbConfiguration(from: &reader) == UsbConfiguration(id: 2))
        #expect(reader.isAtEnd)
    }
}
