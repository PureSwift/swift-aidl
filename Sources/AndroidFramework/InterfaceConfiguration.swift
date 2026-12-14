import Binder

/// `android.net.InterfaceConfiguration`: the address and flags of a network
/// interface.
///
/// Matches `InterfaceConfiguration.writeToParcel`, unchanged from Android 11
/// through 16: the hardware address as a string, whether there is a link
/// address, as an `int32`, and if there is, the address as `writeParcelable`
/// writes a ``LinkAddress``, then a count and each flag as a string.
public struct InterfaceConfiguration: BinderParcelable, Hashable, Sendable {

    public var hardwareAddress: String?
    public var linkAddress: LinkAddress?

    /// Such as `"up"` and `"multicast"`. A set in Java, in no order.
    public var flags: [String?]

    public init(hardwareAddress: String? = nil, linkAddress: LinkAddress? = nil, flags: [String?] = []) {
        self.hardwareAddress = hardwareAddress
        self.linkAddress = linkAddress
        self.flags = flags
    }

    public init(from reader: inout Parcel.Reader) throws {
        hardwareAddress = try reader.readString()
        linkAddress = try reader.readInt32() == 1 ? try reader.readParcelable(LinkAddress.self) : nil
        flags = try reader.readStringArray() ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(hardwareAddress)
        parcel.append(Int32(linkAddress == nil ? 0 : 1))
        if let linkAddress { try parcel.appendParcelable(linkAddress) }
        parcel.appendStringArray(flags)
    }
}
