import Binder

/// `android.net.wifi.WifiNetworkSelectionConfig`: how the device picks a
/// Wi-Fi network. Added in Android 14.
///
/// Matches `WifiNetworkSelectionConfig.writeToParcel`, unchanged from
/// Android 14 through 16: two flags, the override and two more flags as
/// `int32`s, the thresholds of each band with `writeIntArray`, then the
/// frequency weights with `writeSparseArray`, each a `VAL_INTEGER`.
public struct WifiNetworkSelectionConfig: BinderParcelable, Hashable, Sendable {

    /// Whether a network that is good enough is kept while the screen is off.
    public var isSufficiencyCheckEnabledWhenScreenOff: Bool
    public var isSufficiencyCheckEnabledWhenScreenOn: Bool

    /// `ASSOCIATED_NETWORK_SELECTION_OVERRIDE_*`.
    public var associatedNetworkSelectionOverride: Int32

    /// Whether the network the user picked is preferred.
    public var isUserConnectChoiceOverrideEnabled: Bool
    public var isLastSelectionWeightEnabled: Bool

    /// Four RSSIs for the 2.4 GHz band, in dBm, from unusable to good, or
    /// all `0` for the defaults. Java refuses any other count.
    public var rssi2Thresholds: [Int32]
    public var rssi5Thresholds: [Int32]
    public var rssi6Thresholds: [Int32]

    /// `FREQUENCY_WEIGHT_LOW` (`0`) or `FREQUENCY_WEIGHT_HIGH` (`1`) by
    /// frequency in MHz.
    public var frequencyWeights: [Int32: Int32]?

    /// How many thresholds each band has.
    private static let thresholdCount = 4

    public init(
        isSufficiencyCheckEnabledWhenScreenOff: Bool = true, isSufficiencyCheckEnabledWhenScreenOn: Bool = true,
        associatedNetworkSelectionOverride: Int32 = 0, isUserConnectChoiceOverrideEnabled: Bool = true,
        isLastSelectionWeightEnabled: Bool = true, rssi2Thresholds: [Int32] = [0, 0, 0, 0],
        rssi5Thresholds: [Int32] = [0, 0, 0, 0], rssi6Thresholds: [Int32] = [0, 0, 0, 0],
        frequencyWeights: [Int32: Int32]? = [:]
    ) {
        self.isSufficiencyCheckEnabledWhenScreenOff = isSufficiencyCheckEnabledWhenScreenOff
        self.isSufficiencyCheckEnabledWhenScreenOn = isSufficiencyCheckEnabledWhenScreenOn
        self.associatedNetworkSelectionOverride = associatedNetworkSelectionOverride
        self.isUserConnectChoiceOverrideEnabled = isUserConnectChoiceOverrideEnabled
        self.isLastSelectionWeightEnabled = isLastSelectionWeightEnabled
        self.rssi2Thresholds = rssi2Thresholds
        self.rssi5Thresholds = rssi5Thresholds
        self.rssi6Thresholds = rssi6Thresholds
        self.frequencyWeights = frequencyWeights
    }

    public init(from reader: inout Parcel.Reader) throws {
        isSufficiencyCheckEnabledWhenScreenOff = try reader.readBool()
        isSufficiencyCheckEnabledWhenScreenOn = try reader.readBool()
        associatedNetworkSelectionOverride = try reader.readInt32()
        isUserConnectChoiceOverrideEnabled = try reader.readBool()
        isLastSelectionWeightEnabled = try reader.readBool()
        rssi2Thresholds = try Self.readThresholds(from: &reader)
        rssi5Thresholds = try Self.readThresholds(from: &reader)
        rssi6Thresholds = try Self.readThresholds(from: &reader)
        frequencyWeights = try reader.readSparseArray()?.mapValues {
            guard case let .int(weight) = $0 else { throw WifiNetworkSelectionConfigError.nonIntegerWeight }
            return weight
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(isSufficiencyCheckEnabledWhenScreenOff)
        parcel.append(isSufficiencyCheckEnabledWhenScreenOn)
        parcel.append(associatedNetworkSelectionOverride)
        parcel.append(isUserConnectChoiceOverrideEnabled)
        parcel.append(isLastSelectionWeightEnabled)
        for thresholds in [rssi2Thresholds, rssi5Thresholds, rssi6Thresholds] { parcel.appendInt32Array(thresholds) }
        try parcel.appendSparseArray(frequencyWeights?.mapValues { .int($0) })
    }

    /// `readIntArray` into an array of four, whose count must match.
    private static func readThresholds(from reader: inout Parcel.Reader) throws -> [Int32] {
        let thresholds = try reader.readInt32Array()
        guard let thresholds, thresholds.count == thresholdCount else {
            throw ParcelError.invalidLength(Int32(clamping: thresholds?.count ?? -1))
        }
        return thresholds
    }
}

/// Errors reading a ``WifiNetworkSelectionConfig``.
public enum WifiNetworkSelectionConfigError: Error, Equatable, Sendable {

    /// A frequency weight that is not an `Integer`.
    case nonIntegerWeight
}
