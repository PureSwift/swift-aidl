import Binder

/// `android.companion.AssociationRequest`: which device an app wants to be the
/// companion of.
///
/// Matches `AssociationRequest.writeToParcel` for ``AndroidRelease/current``:
/// flags for the booleans and for which of the optional values follow, the
/// filters with `writeParcelableList`, then the rest in the order of the
/// properties. The flags have other bits on 12, 13 and 14. Android 11 writes
/// only ``isSingleDevice`` and the filters.
public struct AssociationRequest: BinderParcelable, Equatable, Sendable {

    /// A device to offer. Each is written with its Java class name.
    public enum DeviceFilter: Hashable, Sendable {
        case bluetooth(BluetoothDeviceFilter)
        case bluetoothLe(BluetoothLeDeviceFilter)
        case wifi(WifiDeviceFilter)
    }

    /// Whether to look for one device, which the filters describe, and not
    /// offer a list.
    public var isSingleDevice = false

    /// Whether the app finds the device itself. Not written before Android 13,
    /// like ``forcesConfirmation``.
    public var isSelfManaged = false

    /// Whether to ask the user even when that could be skipped.
    public var forcesConfirmation = false

    /// Set by the system. Not written before Android 12.
    public var skipsPrompt = false

    /// Not written before Android 16.
    public var skipsRoleGrant = false

    /// Empty for any device.
    public var deviceFilters: [DeviceFilter] = []

    /// Such as `DEVICE_PROFILE_WATCH`,
    /// `"android.app.role.COMPANION_DEVICE_WATCH"`. Not written before Android
    /// 12, like ``packageName``, ``deviceProfilePrivilegesDescription`` and
    /// ``creationTime``.
    public var deviceProfile: String?

    /// What to call a self-managed device. Not written before Android 13.
    public var displayName: CharSequence?

    /// What the user chose. Set by the system. Not written before Android 14.
    public var associatedDevice: AssociatedDevice?

    /// The app that asks, which Android 12 names `mCallingPackage`. Set by the
    /// system.
    public var packageName: String?

    /// Set by the system. Not written before Android 13.
    public var userId: Int32 = 0

    /// What ``deviceProfile`` lets the app do. A `String8` from Android 14.
    public var deviceProfilePrivilegesDescription: String?

    /// Milliseconds since 1970.
    public var creationTime: Int64 = 0

    /// Not written before Android 16.
    public var deviceIcon: Icon?

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        let flags = Flag.current
        let bits = try reader.readInt32()
        func has(_ flag: Int32) -> Bool { bits & flag != 0 }
        isSingleDevice = has(flags.singleDevice)
        isSelfManaged = has(flags.selfManaged)
        forcesConfirmation = has(flags.forceConfirmation)
        skipsPrompt = has(flags.skipPrompt)
        skipsRoleGrant = has(flags.skipRoleGrant)
        deviceFilters = try reader.readArray { try DeviceFilter(from: &$0) } ?? []
        guard release >= .android12 else { return }
        if has(flags.deviceProfile) { deviceProfile = try reader.readString() }
        if has(flags.displayName) { displayName = try reader.readCharSequence() }
        if has(flags.associatedDevice) { associatedDevice = try reader.readPresent(AssociatedDevice.self) }
        if has(flags.packageName) { packageName = try reader.readString() }
        if release >= .android13 { userId = try reader.readInt32() }
        if has(flags.privilegesDescription) {
            deviceProfilePrivilegesDescription =
                release >= .android14 ? try reader.readString8() : try reader.readString()
        }
        creationTime = try reader.readInt64()
        if release >= .android16 { deviceIcon = try reader.readPresent(Icon.self) }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        let flags = Flag.current
        var bits: Int32 = 0
        if isSingleDevice { bits |= flags.singleDevice }
        if isSelfManaged { bits |= flags.selfManaged }
        if forcesConfirmation { bits |= flags.forceConfirmation }
        if skipsPrompt { bits |= flags.skipPrompt }
        if skipsRoleGrant { bits |= flags.skipRoleGrant }
        if deviceProfile != nil { bits |= flags.deviceProfile }
        if displayName != nil { bits |= flags.displayName }
        if associatedDevice != nil { bits |= flags.associatedDevice }
        if packageName != nil { bits |= flags.packageName }
        if deviceProfilePrivilegesDescription != nil { bits |= flags.privilegesDescription }
        parcel.append(bits)
        parcel.append(Int32(deviceFilters.count))
        for filter in deviceFilters { try filter.write(to: &parcel) }
        guard release >= .android12 else { return }
        if let deviceProfile { parcel.append(deviceProfile) }
        if release >= .android13, let displayName { try parcel.appendCharSequence(displayName) }
        if release >= .android14, let associatedDevice { try parcel.appendPresent(associatedDevice) }
        if let packageName { parcel.append(packageName) }
        if release >= .android13 { parcel.append(userId) }
        if let description = deviceProfilePrivilegesDescription {
            if release >= .android14 { parcel.appendString8(description) } else { parcel.append(description) }
        }
        parcel.append(creationTime)
        if release >= .android16 { try parcel.appendPresent(deviceIcon) }
    }
}

private extension AssociationRequest {

    /// The bit of each flag, `0` when a release does not have it.
    struct Flag {
        var singleDevice: Int32 = 0x1
        var selfManaged: Int32 = 0
        var forceConfirmation: Int32 = 0
        var skipPrompt: Int32 = 0
        var skipRoleGrant: Int32 = 0
        var deviceProfile: Int32 = 0
        var displayName: Int32 = 0
        var associatedDevice: Int32 = 0
        var packageName: Int32 = 0
        var privilegesDescription: Int32 = 0

        static var current: Flag {
            let release = AndroidRelease.current
            if release >= .android14 {
                return Flag(
                    selfManaged: 0x2, forceConfirmation: 0x4, skipPrompt: 0x8,
                    skipRoleGrant: release >= .android16 ? 0x200 : 0, deviceProfile: 0x10, displayName: 0x20,
                    associatedDevice: 0x40, packageName: 0x80, privilegesDescription: 0x100
                )
            } else if release >= .android13 {
                return Flag(
                    selfManaged: 0x10, forceConfirmation: 0x20, skipPrompt: 0x400, deviceProfile: 0x4,
                    displayName: 0x8, packageName: 0x40, privilegesDescription: 0x100
                )
            } else if release >= .android12 {
                return Flag(skipPrompt: 0x40, deviceProfile: 0x4, packageName: 0x8, privilegesDescription: 0x10)
            }
            return Flag()
        }
    }
}

private extension AssociationRequest.DeviceFilter {

    /// `readParcelable` of any filter.
    init(from reader: inout Parcel.Reader) throws {
        switch try reader.readString() {
        case BluetoothDeviceFilter.javaClassName: self = .bluetooth(try BluetoothDeviceFilter(from: &reader))
        case BluetoothLeDeviceFilter.javaClassName: self = .bluetoothLe(try BluetoothLeDeviceFilter(from: &reader))
        case WifiDeviceFilter.javaClassName: self = .wifi(try WifiDeviceFilter(from: &reader))
        case let name:
            throw ParcelableClassError(expected: "android.companion.DeviceFilter", actual: name ?? "null")
        }
    }

    /// `writeParcelable`.
    func write(to parcel: inout Parcel) throws {
        switch self {
        case let .bluetooth(filter): try parcel.appendParcelable(filter)
        case let .bluetoothLe(filter): try parcel.appendParcelable(filter)
        case let .wifi(filter): try parcel.appendParcelable(filter)
        }
    }
}
