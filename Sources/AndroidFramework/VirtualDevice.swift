import Binder

/// `android.companion.virtual.VirtualDevice`: a virtual device, such as a
/// laptop that apps are streamed to. Added in Android 14.
///
/// Matches `VirtualDevice.writeToParcel` for ``AndroidRelease/current``: the
/// id as an `int32` and the name as a `String8`. Android 15 adds the device's
/// `IVirtualDevice` binder before the id, the persistent id as a `String8`
/// between the two, and the display name as a `CharSequence` (plain text only)
/// at the end.
public struct VirtualDevice: BinderParcelable, Hashable, Sendable {

    /// The device's `IVirtualDevice`. Not written before Android 15, like
    /// ``persistentId`` and ``displayName``.
    public var virtualDevice: BinderToken?
    public var id: Int32

    /// The same each time the device connects, unlike ``id``.
    public var persistentId: String?
    public var name: String?
    public var displayName: String?

    public init(
        virtualDevice: BinderToken? = nil, id: Int32, persistentId: String? = nil, name: String?,
        displayName: String? = nil
    ) {
        self.virtualDevice = virtualDevice
        self.id = id
        self.persistentId = persistentId
        self.name = name
        self.displayName = displayName
    }

    public init(from reader: inout Parcel.Reader) throws {
        let isAndroid15 = AndroidRelease.current >= .android15
        virtualDevice = isAndroid15 ? try reader.readToken() : nil
        id = try reader.readInt32()
        persistentId = isAndroid15 ? try reader.readString8() : nil
        name = try reader.readString8()
        displayName = isAndroid15 ? try reader.readCharSequence() : nil
    }

    public func write(to parcel: inout Parcel) throws {
        let isAndroid15 = AndroidRelease.current >= .android15
        if isAndroid15 { parcel.appendToken(virtualDevice) }
        parcel.append(id)
        if isAndroid15 { parcel.appendString8(persistentId) }
        parcel.appendString8(name)
        if isAndroid15 { parcel.appendCharSequence(displayName) }
    }
}
