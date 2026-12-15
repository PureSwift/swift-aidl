import Binder

/// `android.net.wifi.rtt.CivicLocation`: the address of an access point.
///
/// Matches `CivicLocation.writeToParcel`, unchanged from Android 11 through
/// 16: whether it is valid as a byte, which takes an `int32`, the country code
/// as a string, then the elements with `writeSparseArray`, where each value is
/// a byte array.
public struct CivicLocation: BinderParcelable, Hashable, Sendable {

    public var isValid: Bool

    /// Two letters, such as `"US"`.
    public var countryCode: String?

    /// Each part of the address as UTF-8, by `CivicLocationKeys`, such as
    /// `CITY` (`3`).
    public var elements: [Int32: [UInt8]]

    public init(isValid: Bool = true, countryCode: String?, elements: [Int32: [UInt8]] = [:]) {
        self.isValid = isValid
        self.countryCode = countryCode
        self.elements = elements
    }

    public init(from reader: inout Parcel.Reader) throws {
        isValid = try reader.readInt32() != 0
        countryCode = try reader.readString()
        let entries = try reader.readArray {
            let key = try $0.readInt32()
            let value = try Bundle.Value(from: &$0)
            guard case let .byteArray(bytes) = value else {
                throw ParcelableClassError(expected: "byte[]", actual: "\(value)")
            }
            return (key, bytes)
        }
        elements = Dictionary(entries ?? []) { $1 }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(isValid ? 1 : 0))
        parcel.appendOptionalString(countryCode)
        parcel.append(Int32(elements.count))
        // A `SparseArray` is in ascending order.
        for (key, bytes) in elements.sorted(by: { $0.key < $1.key }) {
            parcel.append(key)
            try Bundle.Value.byteArray(bytes).write(to: &parcel)
        }
    }
}
