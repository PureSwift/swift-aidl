import Binder

/// `android.companion.AssociationInfo`: an association between a companion
/// app and a device. Android 13 is the first release to send it.
///
/// Matches `AssociationInfo.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Changes |
/// |---|---|
/// | 13 | ID, user, package, MAC address, display name, device profile, self-managed, notify when nearby, approval and last connection times |
/// | 14 | adds the associated device, revoked, and the system data sync flags |
/// | 15 | adds the tag, after the package, and pending |
/// | 16 | drops the tag; adds the device icon and the device ID |
///
/// On Android 16 the icon and the device ID are each sent behind a marker,
/// and only when the `association_device_icon` and `association_tag` feature
/// flags are on. This writes them whenever they are present, and reads them
/// whenever their marker is set, as a device with the flags on does.
public struct AssociationInfo: BinderParcelable, Equatable, Sendable {

    public var id: Int32
    public var userId: Int32
    public var packageName: String?

    /// Android 15 only.
    public var tag: String?
    public var deviceMacAddress: MacAddress?
    public var displayName: CharSequence?

    /// `AssociationRequest.DEVICE_PROFILE_*`, or `nil` for none.
    public var deviceProfile: String?

    /// Android 14 added it.
    public var associatedDevice: AssociatedDevice?
    public var isSelfManaged: Bool = false
    public var notifiesOnDeviceNearby: Bool = false

    /// Android 14 added it.
    public var isRevoked: Bool = false

    /// Android 15 added it.
    public var isPending: Bool = false

    /// Wall-clock milliseconds, as is the next.
    public var timeApprovedMs: Int64 = 0

    /// `Long.MAX_VALUE` when it has never connected.
    public var lastTimeConnectedMs: Int64 = .max

    /// `CompanionDeviceManager.FLAG_*` bits. Android 14 added it.
    public var systemDataSyncFlags: Int32 = 0

    /// Android 16 added it, as it did the next.
    public var deviceIcon: Icon?
    public var deviceId: DeviceId?

    public init(id: Int32, userId: Int32, packageName: String?) {
        self.id = id
        self.userId = userId
        self.packageName = packageName
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init(id: try reader.readInt32(), userId: try reader.readInt32(), packageName: try reader.readString())
        if release == .android15 { tag = try reader.readString() }
        deviceMacAddress = try reader.readPresent(MacAddress.self)
        displayName = try reader.readCharSequence()
        deviceProfile = try reader.readString()
        if release >= .android14 { associatedDevice = try reader.readPresent(AssociatedDevice.self) }
        isSelfManaged = try reader.readBool()
        notifiesOnDeviceNearby = try reader.readBool()
        if release >= .android14 { isRevoked = try reader.readBool() }
        if release >= .android15 { isPending = try reader.readBool() }
        timeApprovedMs = try reader.readInt64()
        lastTimeConnectedMs = try reader.readInt64()
        guard release >= .android14 else { return }
        systemDataSyncFlags = try reader.readInt32()
        guard release >= .android16 else { return }
        if try reader.readInt32() == 1 { deviceIcon = try Icon(from: &reader) }
        if try reader.readInt32() == 1 { deviceId = try reader.readPresent(DeviceId.self) }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(id)
        parcel.append(userId)
        parcel.appendOptionalString(packageName)
        if release == .android15 { parcel.appendOptionalString(tag) }
        try parcel.appendPresent(deviceMacAddress)
        try parcel.appendCharSequence(displayName)
        parcel.appendOptionalString(deviceProfile)
        if release >= .android14 { try parcel.appendPresent(associatedDevice) }
        parcel.append(isSelfManaged)
        parcel.append(notifiesOnDeviceNearby)
        if release >= .android14 { parcel.append(isRevoked) }
        if release >= .android15 { parcel.append(isPending) }
        parcel.append(timeApprovedMs)
        parcel.append(lastTimeConnectedMs)
        guard release >= .android14 else { return }
        parcel.append(systemDataSyncFlags)
        guard release >= .android16 else { return }
        if let deviceIcon {
            parcel.append(Int32(1))
            try deviceIcon.write(to: &parcel)
        } else {
            parcel.append(Int32(0))
        }
        if let deviceId {
            parcel.append(Int32(1))
            try parcel.appendPresent(deviceId)
        } else {
            parcel.append(Int32(0))
        }
    }
}
