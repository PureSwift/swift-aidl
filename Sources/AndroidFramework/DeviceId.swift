import Binder

/// `android.companion.DeviceId`: an app's identifier for an associated
/// device. Android 16 added it.
///
/// Matches `DeviceId.writeToParcel`: a marker and the custom ID as a UTF-8
/// string when there is one, then the MAC address as a typed object.
public struct DeviceId: BinderParcelable, Hashable, Sendable {

    public var customId: String?
    public var macAddress: MacAddress?

    public init(customId: String? = nil, macAddress: MacAddress? = nil) {
        self.customId = customId
        self.macAddress = macAddress
    }

    public init(from reader: inout Parcel.Reader) throws {
        let customId = try reader.readInt32() == 1 ? try reader.readString8() : nil
        self.init(customId: customId, macAddress: try reader.readPresent(MacAddress.self))
    }

    public func write(to parcel: inout Parcel) throws {
        if let customId {
            parcel.append(Int32(1))
            parcel.appendString8(customId)
        } else {
            parcel.append(Int32(0))
        }
        try parcel.appendPresent(macAddress)
    }
}
