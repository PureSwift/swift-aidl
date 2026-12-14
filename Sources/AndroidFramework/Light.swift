import Binder

/// `android.hardware.lights.Light`: a light on the device, or on an input
/// device connected to it.
///
/// Matches `Light.writeToParcel` for ``AndroidRelease/current``: the id as an
/// `int32`, from Android 12 the name as a string, the ordinal and type as
/// `int32`s, from Android 12 the capabilities as an `int32`, then, from
/// Android 15, the preferred brightness levels with `writeIntArray`.
public struct Light: BinderParcelable, Hashable, Sendable {

    public var id: Int32

    /// Not written before Android 12.
    public var name: String?
    public var ordinal: Int32

    /// `LIGHT_TYPE_*`, such as `LIGHT_TYPE_MICROPHONE` (`8`).
    public var type: Int32

    /// `LIGHT_CAPABILITY_*` bits, such as `LIGHT_CAPABILITY_BRIGHTNESS`
    /// (`1`). Not written before Android 12.
    public var capabilities: Int32

    /// Not written before Android 15.
    public var preferredBrightnessLevels: [Int32]?

    public init(
        id: Int32, name: String? = nil, ordinal: Int32 = 0, type: Int32, capabilities: Int32 = 0,
        preferredBrightnessLevels: [Int32]? = nil
    ) {
        self.id = id
        self.name = name
        self.ordinal = ordinal
        self.type = type
        self.capabilities = capabilities
        self.preferredBrightnessLevels = preferredBrightnessLevels
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readInt32()
        name = AndroidRelease.current >= .android12 ? try reader.readString() : nil
        ordinal = try reader.readInt32()
        type = try reader.readInt32()
        capabilities = AndroidRelease.current >= .android12 ? try reader.readInt32() : 0
        preferredBrightnessLevels = AndroidRelease.current >= .android15 ? try reader.readInt32Array() : nil
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        if AndroidRelease.current >= .android12 { parcel.appendOptionalString(name) }
        parcel.append(ordinal)
        parcel.append(type)
        if AndroidRelease.current >= .android12 { parcel.append(capabilities) }
        if AndroidRelease.current >= .android15 { parcel.appendInt32Array(preferredBrightnessLevels) }
    }
}
