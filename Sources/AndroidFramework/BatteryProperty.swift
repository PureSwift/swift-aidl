import Binder

/// `android.os.BatteryProperty`: a fact about the battery, such as its
/// charge.
///
/// Matches `BatteryProperty.writeToParcel` for ``AndroidRelease/current``.
/// Android 15 added the string.
public struct BatteryProperty: BinderParcelable, Hashable, Sendable {

    public var value: Int64 = 0

    /// For the properties that are text, such as the serial number. Android
    /// 15 and later.
    public var stringValue: String?

    public init(value: Int64 = 0, stringValue: String? = nil) {
        self.value = value
        self.stringValue = stringValue
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        value = try reader.readInt64()
        if release >= .android15 { stringValue = try reader.readString8() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(value)
        if release >= .android15 { parcel.appendString8(stringValue) }
    }
}
