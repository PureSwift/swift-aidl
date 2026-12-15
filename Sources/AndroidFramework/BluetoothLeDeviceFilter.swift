import Binder

/// `android.companion.BluetoothLeDeviceFilter`: which Bluetooth LE devices an
/// ``AssociationRequest`` offers, and how to name them.
///
/// Matches `BluetoothLeDeviceFilter.writeToParcel`, unchanged from Android 11
/// through 16: the fields in the order of the properties, with the filter
/// with `writeParcelable`.
public struct BluetoothLeDeviceFilter: BinderParcelable, Hashable, Sendable {

    /// A Java regular expression.
    public var namePattern: String?
    public var scanFilter: BluetoothLeScanFilter? = BluetoothLeScanFilter()

    /// What the advertisement must hold.
    public var rawDataFilter: [UInt8]?

    /// Which bits of ``rawDataFilter`` to compare.
    public var rawDataFilterMask: [UInt8]?

    /// Goes before the part of the advertisement or name that is kept, in the
    /// name shown. Java ignores the rest when this is nil.
    public var renamePrefix: String?
    public var renameSuffix: String?

    /// Where in the advertisement the part to keep is, or `-1` to use the
    /// name.
    public var renameBytesFrom: Int32 = -1
    public var renameBytesLength: Int32 = 0
    public var renameNameFrom: Int32 = -1
    public var renameNameLength: Int32 = 0
    public var renamesInReverseByteOrder = false

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        namePattern = try reader.readString()
        scanFilter = try reader.readParcelable(BluetoothLeScanFilter.self)
        rawDataFilter = try reader.readBytes()
        rawDataFilterMask = try reader.readBytes()
        renamePrefix = try reader.readString()
        renameSuffix = try reader.readString()
        renameBytesFrom = try reader.readInt32()
        renameBytesLength = try reader.readInt32()
        renameNameFrom = try reader.readInt32()
        renameNameLength = try reader.readInt32()
        renamesInReverseByteOrder = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(namePattern)
        try parcel.appendParcelable(scanFilter)
        if let rawDataFilter { parcel.append(bytes: rawDataFilter) } else { parcel.appendNullBytes() }
        if let rawDataFilterMask { parcel.append(bytes: rawDataFilterMask) } else { parcel.appendNullBytes() }
        parcel.appendOptionalString(renamePrefix)
        parcel.appendOptionalString(renameSuffix)
        parcel.append(renameBytesFrom)
        parcel.append(renameBytesLength)
        parcel.append(renameNameFrom)
        parcel.append(renameNameLength)
        parcel.append(renamesInReverseByteOrder)
    }
}
