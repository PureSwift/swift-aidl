import Binder

/// `android.bluetooth.le.TransportBlockFilter`: which Transport Discovery
/// Service (TDS) advertisements a ``BluetoothLeScanFilter`` matches. Added in
/// Android 14.
///
/// Matches `TransportBlockFilter.writeToParcel`, unchanged from Android 14
/// through 16: three `int32`s, then the data, its mask and the hash, each as a
/// marker, its length and a byte array. The mask is written only after data.
public struct TransportBlockFilter: BinderParcelable, Hashable, Sendable {

    /// The organization that defines the data.
    public var orgId: Int32
    public var tdsFlags: Int32

    /// Which bits of ``tdsFlags`` to compare.
    public var tdsFlagsMask: Int32
    public var transportData: [UInt8]?

    /// Which bits of ``transportData`` to compare. Not written without it.
    public var transportDataMask: [UInt8]?

    /// Matches Wi-Fi Neighbor Awareness Networking services.
    public var wifiNanHash: [UInt8]?

    public init(
        orgId: Int32, tdsFlags: Int32 = 0, tdsFlagsMask: Int32 = 0, transportData: [UInt8]? = nil,
        transportDataMask: [UInt8]? = nil, wifiNanHash: [UInt8]? = nil
    ) {
        self.orgId = orgId
        self.tdsFlags = tdsFlags
        self.tdsFlagsMask = tdsFlagsMask
        self.transportData = transportData
        self.transportDataMask = transportDataMask
        self.wifiNanHash = wifiNanHash
    }

    public init(from reader: inout Parcel.Reader) throws {
        orgId = try reader.readInt32()
        tdsFlags = try reader.readInt32()
        tdsFlagsMask = try reader.readInt32()
        (transportData, transportDataMask) = try reader.readMaskedBytes()
        wifiNanHash = try reader.readPresentBytes()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(orgId)
        parcel.append(tdsFlags)
        parcel.append(tdsFlagsMask)
        parcel.appendMaskedBytes(transportData, mask: transportDataMask)
        parcel.appendPresentBytes(wifiNanHash)
    }
}

/// How Bluetooth LE filters write byte arrays.
extension Parcel {

    /// `1`, the length, then a byte array, which has its own length; `0` for
    /// nil.
    mutating func appendPresentBytes(_ bytes: [UInt8]?) {
        append(Int32(bytes == nil ? 0 : 1))
        guard let bytes else { return }
        append(Int32(bytes.count))
        append(bytes: bytes)
    }

    /// Data, then its mask only if there is data.
    mutating func appendMaskedBytes(_ bytes: [UInt8]?, mask: [UInt8]?) {
        appendPresentBytes(bytes)
        if bytes != nil { appendPresentBytes(mask) }
    }
}

extension Parcel.Reader {

    /// What ``Parcel/appendPresentBytes(_:)`` writes. Java fails too when the
    /// lengths differ.
    mutating func readPresentBytes() throws -> [UInt8]? {
        guard try readInt32() != 0 else { return nil }
        let count = try readInt32()
        guard let bytes = try readBytes(), bytes.count == count else { throw ParcelError.invalidLength(count) }
        return bytes
    }

    /// What ``Parcel/appendMaskedBytes(_:mask:)`` writes.
    mutating func readMaskedBytes() throws -> (bytes: [UInt8]?, mask: [UInt8]?) {
        guard let bytes = try readPresentBytes() else { return (nil, nil) }
        return (bytes, try readPresentBytes())
    }
}
