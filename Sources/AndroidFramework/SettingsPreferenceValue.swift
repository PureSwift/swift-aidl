import Binder

/// `android.service.settings.preferences.SettingsPreferenceValue`: the value
/// of a setting.
///
/// Matches `SettingsPreferenceValue.writeToParcel` on Android 16, which added
/// it: the type, then the value.
public enum SettingsPreferenceValue: BinderParcelable, Hashable, Sendable {

    /// `TYPE_BOOLEAN`.
    case bool(Bool)

    /// `TYPE_LONG`.
    case long(Int64)

    /// `TYPE_DOUBLE`.
    case double(Double)

    /// `TYPE_STRING`.
    case string(String?)

    /// `TYPE_INT`.
    case int(Int32)

    public init(from reader: inout Parcel.Reader) throws {
        let type = try reader.readInt32()
        switch type {
        case 0: self = .bool(try reader.readBool())
        case 1: self = .long(try reader.readInt64())
        case 2: self = .double(try reader.readDouble())
        case 3: self = .string(try reader.readString())
        case 4: self = .int(try reader.readInt32())
        default: throw SettingsPreferenceValueError.unknownType(type)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        switch self {
        case let .bool(value):
            parcel.append(Int32(0))
            parcel.append(value)
        case let .long(value):
            parcel.append(Int32(1))
            parcel.append(value)
        case let .double(value):
            parcel.append(Int32(2))
            parcel.appendDouble(value)
        case let .string(value):
            parcel.append(Int32(3))
            parcel.appendOptionalString(value)
        case let .int(value):
            parcel.append(Int32(4))
            parcel.append(value)
        }
    }
}

/// Why a ``SettingsPreferenceValue`` could not be read.
public enum SettingsPreferenceValueError: Error, Equatable, Sendable {

    /// The type is not one that Android 16 has.
    case unknownType(Int32)
}
