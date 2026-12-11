import Binder

/// `android.flags.SyncableFlag`: a feature flag that the flag service keeps
/// in sync across processes. Android 15 added it.
///
/// Matches `SyncableFlag.writeToParcel`: the namespace, name and value as
/// `String16`s, then whether the flag is dynamic and whether it is
/// overridden.
public struct SyncableFlag: BinderParcelable, Hashable, Sendable {

    public var namespace: String
    public var name: String
    public var value: String
    public var isDynamic: Bool
    public var isOverridden: Bool

    public init(namespace: String, name: String, value: String, isDynamic: Bool = false, isOverridden: Bool = false) {
        self.namespace = namespace
        self.name = name
        self.value = value
        self.isDynamic = isDynamic
        self.isOverridden = isOverridden
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let namespace = try reader.readString(), let name = try reader.readString(),
            let value = try reader.readString()
        else {
            throw ParcelError.invalidLength(-1)
        }
        self.init(
            namespace: namespace, name: name, value: value,
            isDynamic: try reader.readBool(), isOverridden: try reader.readBool()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(namespace)
        parcel.append(name)
        parcel.append(value)
        parcel.append(isDynamic)
        parcel.append(isOverridden)
    }
}
