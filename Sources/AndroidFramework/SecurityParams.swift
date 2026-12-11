import Binder

/// `android.net.wifi.SecurityParams`: one security type a Wi-Fi network
/// allows, with its ciphers and protocols. Android 12 added it.
///
/// Matches `SecurityParams.writeToParcel`, unchanged from Android 12 through
/// 16: the security type, whether it is enabled, seven bit sets, then four
/// flags. Bit sets are written as `WifiConfiguration.writeBitSet` writes them.
public struct SecurityParams: BinderParcelable, Hashable, Sendable {

    /// `WifiConfiguration.SECURITY_TYPE_*`.
    public var securityType: Int32
    public var isEnabled: Bool = true

    /// `WifiConfiguration.KeyMgmt` bits, as are the next six with their own
    /// constants.
    public var allowedKeyManagement: Set<Int32> = []
    public var allowedProtocols: Set<Int32> = []
    public var allowedAuthAlgorithms: Set<Int32> = []
    public var allowedPairwiseCiphers: Set<Int32> = []
    public var allowedGroupCiphers: Set<Int32> = []
    public var allowedGroupManagementCiphers: Set<Int32> = []
    public var allowedSuiteBCiphers: Set<Int32> = []
    public var requiresPmf: Bool = false
    public var isAddedByAutoUpgrade: Bool = false
    public var isSaeH2eOnlyMode: Bool = false
    public var isSaePkOnlyMode: Bool = false

    public init(securityType: Int32) {
        self.securityType = securityType
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(securityType: try reader.readInt32())
        isEnabled = try reader.readBool()
        allowedKeyManagement = try reader.readBitSet()
        allowedProtocols = try reader.readBitSet()
        allowedAuthAlgorithms = try reader.readBitSet()
        allowedPairwiseCiphers = try reader.readBitSet()
        allowedGroupCiphers = try reader.readBitSet()
        allowedGroupManagementCiphers = try reader.readBitSet()
        allowedSuiteBCiphers = try reader.readBitSet()
        requiresPmf = try reader.readBool()
        isAddedByAutoUpgrade = try reader.readBool()
        isSaeH2eOnlyMode = try reader.readBool()
        isSaePkOnlyMode = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(securityType)
        parcel.append(isEnabled)
        parcel.appendBitSet(allowedKeyManagement)
        parcel.appendBitSet(allowedProtocols)
        parcel.appendBitSet(allowedAuthAlgorithms)
        parcel.appendBitSet(allowedPairwiseCiphers)
        parcel.appendBitSet(allowedGroupCiphers)
        parcel.appendBitSet(allowedGroupManagementCiphers)
        parcel.appendBitSet(allowedSuiteBCiphers)
        parcel.append(requiresPmf)
        parcel.append(isAddedByAutoUpgrade)
        parcel.append(isSaeH2eOnlyMode)
        parcel.append(isSaePkOnlyMode)
    }
}

extension Parcel {

    /// `WifiConfiguration.writeBitSet`: the number of set bits, then each set
    /// bit's index, ascending.
    mutating func appendBitSet(_ bits: Set<Int32>) {
        append(Int32(bits.count))
        for bit in bits.sorted() { append(bit) }
    }
}

extension Parcel.Reader {

    /// `WifiConfiguration.readBitSet`.
    mutating func readBitSet() throws -> Set<Int32> {
        var bits = Set<Int32>()
        for _ in 0 ..< max(try readInt32(), 0) { bits.insert(try readInt32()) }
        return bits
    }
}
