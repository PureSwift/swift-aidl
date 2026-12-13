import Binder

/// `android.net.wifi.p2p.WifiP2pInfo`: the state of a Wi-Fi Direct group
/// connection.
///
/// Matches `WifiP2pInfo.writeToParcel`, unchanged from Android 11 through 16
/// (in the Wi-Fi module from Android 12): whether a group formed, whether
/// this device owns it, then `1` and the owner's address as a byte array, or
/// `0` for none; each flag an `int32`, set only when it is `1`.
public struct WifiP2pInfo: BinderParcelable, Hashable, Sendable {

    public var groupFormed: Bool
    public var isGroupOwner: Bool

    /// The group owner's IPv4 or IPv6 address, 4 or 16 bytes, in network
    /// order. Java drops an address of any other length when it reads one.
    public var groupOwnerAddress: [UInt8]?

    public init(groupFormed: Bool = false, isGroupOwner: Bool = false, groupOwnerAddress: [UInt8]? = nil) {
        self.groupFormed = groupFormed
        self.isGroupOwner = isGroupOwner
        self.groupOwnerAddress = groupOwnerAddress
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.groupFormed = try reader.readInt32() == 1
        self.isGroupOwner = try reader.readInt32() == 1
        if try reader.readInt32() == 1, let address = try reader.readBytes(), [4, 16].contains(address.count) {
            self.groupOwnerAddress = address
        } else {
            self.groupOwnerAddress = nil
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(groupFormed ? 1 : 0))
        parcel.append(Int32(isGroupOwner ? 1 : 0))
        if let groupOwnerAddress {
            guard [4, 16].contains(groupOwnerAddress.count) else {
                throw WifiP2pInfoError.invalidAddressLength(groupOwnerAddress.count)
            }
            parcel.append(Int32(1))
            parcel.append(bytes: groupOwnerAddress)
        } else {
            parcel.append(Int32(0))
        }
    }
}

/// A ``WifiP2pInfo`` that cannot be written.
public enum WifiP2pInfoError: Error, Equatable, Sendable {
    /// An address that is not 4 or 16 bytes, which Java would fail to send.
    case invalidAddressLength(Int)
}
