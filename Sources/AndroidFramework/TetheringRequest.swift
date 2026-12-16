import Binder

/// `TetheringManager.TetheringRequest`: how to share the device's connection.
///
/// Matches `TetheringRequest.writeToParcel` for ``AndroidRelease/current``,
/// from Android 15, which made it a parcelable: a `TetheringRequestParcel`
/// behind its class name. That is a structured parcelable: its size, which
/// counts itself, then the fields. Those a shorter one leaves out take their
/// defaults, and bytes after the ones this knows are skipped. Android 16 adds
/// the fields marked so, the first of them at the start.
public struct TetheringRequest: JavaParcelable, Equatable {

    public static var javaClassName: String { "android.net.TetheringManager$TetheringRequest" }

    private static let fieldsClassName = "android.net.TetheringRequestParcel"

    /// `REQUEST_TYPE_*`. Android 16 and later.
    public var requestType: Int32 = 0

    /// `TETHERING_*`.
    public var tetheringType: Int32 = 0

    /// The device's address, and the only client's, or `nil` to pick them.
    public var localIPv4Address: LinkAddress?
    public var staticClientAddress: LinkAddress?

    public var isExemptFromEntitlementCheck = false
    public var showsProvisioningUi = false

    /// `CONNECTIVITY_SCOPE_*`.
    public var connectivityScope: Int32 = 0

    /// Android 16 and later, as are the rest.
    public var softApConfiguration: SoftApConfiguration?

    /// The app that asked, set by the system.
    public var uid: Int32 = 0
    public var packageName: String?

    public var interfaceName: String?

    /// Java starts with showing the provisioning screen if one is needed, and
    /// the global scope.
    public init(tetheringType: Int32) {
        self.tetheringType = tetheringType
        showsProvisioningUi = true
        connectivityScope = 1
        uid = -1
    }

    public init(from reader: inout Parcel.Reader) throws {
        let name = try reader.readString()
        guard name == Self.fieldsClassName else {
            throw ParcelableClassError(expected: Self.fieldsClassName, actual: name ?? "null")
        }
        let start = reader.offset
        let size = try reader.readInt32()
        guard size >= 4, size.isMultiple(of: 4) else { throw ParcelError.invalidLength(size) }
        let end = start + Int(size)
        let hasAndroid16Fields = AndroidRelease.current >= .android16
        if hasAndroid16Fields, reader.offset < end { requestType = try reader.readInt32() }
        if reader.offset < end { tetheringType = try reader.readInt32() }
        if reader.offset < end { localIPv4Address = try reader.readPresent(LinkAddress.self) }
        if reader.offset < end { staticClientAddress = try reader.readPresent(LinkAddress.self) }
        if reader.offset < end { isExemptFromEntitlementCheck = try reader.readBool() }
        if reader.offset < end { showsProvisioningUi = try reader.readBool() }
        if reader.offset < end { connectivityScope = try reader.readInt32() }
        if hasAndroid16Fields {
            if reader.offset < end { softApConfiguration = try reader.readPresent(SoftApConfiguration.self) }
            if reader.offset < end { uid = try reader.readInt32() }
            if reader.offset < end { packageName = try reader.readString() }
            if reader.offset < end { interfaceName = try reader.readString() }
        }
        guard reader.offset <= end else { throw ParcelError.invalidLength(size) }
        _ = try reader.read(count: end - reader.offset)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Self.fieldsClassName)
        var fields = Parcel()
        try writeFields(to: &fields)
        parcel.append(Int32(4 + fields.count))
        try writeFields(to: &parcel)
    }

    private func writeFields(to parcel: inout Parcel) throws {
        let hasAndroid16Fields = AndroidRelease.current >= .android16
        if hasAndroid16Fields { parcel.append(requestType) }
        parcel.append(tetheringType)
        try parcel.appendPresent(localIPv4Address)
        try parcel.appendPresent(staticClientAddress)
        parcel.append(isExemptFromEntitlementCheck)
        parcel.append(showsProvisioningUi)
        parcel.append(connectivityScope)
        if hasAndroid16Fields {
            try parcel.appendPresent(softApConfiguration)
            parcel.append(uid)
            parcel.appendOptionalString(packageName)
            parcel.appendOptionalString(interfaceName)
        }
    }
}
