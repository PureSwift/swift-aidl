import Binder

/// `android.os.CoolingDevice`: something that cools the device, and how hard
/// it is working.
///
/// Matches `CoolingDevice.writeToParcel`, unchanged from Android 11 through
/// 16: the value as an `int64`, the type as an `int32`, then the name as a
/// string.
public struct CoolingDevice: BinderParcelable, Hashable, Sendable {

    /// The throttle state of the device; `0` when it is not throttled.
    public var value: Int64

    /// `CoolingDevice.TYPE_*`.
    public var type: Int32
    public var name: String?

    public init(value: Int64, type: Int32, name: String?) {
        self.value = value
        self.type = type
        self.name = name
    }

    public init(from reader: inout Parcel.Reader) throws {
        value = try reader.readInt64()
        type = try reader.readInt32()
        name = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(value)
        parcel.append(type)
        parcel.appendOptionalString(name)
    }
}
