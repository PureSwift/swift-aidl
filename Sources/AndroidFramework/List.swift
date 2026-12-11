import Binder

/// AIDL's untyped `List` (`java.util.List` with no type argument), as Java's
/// `Parcel.writeList` writes it.
///
/// The layout is an `int32` element count (`-1` for null), then each element
/// as `writeValue` writes it: a `VAL_*` type tag and the value, the same
/// encoding as ``Bundle``'s values. There is no presence marker; generated
/// bindings read and write a nullable list with ``read(from:)`` and
/// ``write(_:to:)``.
///
/// A typed `List<T>` generates a Swift array instead; this type is only for
/// the untyped form.
public struct List: BinderParcelable, Sendable, Equatable, ExpressibleByArrayLiteral {

    /// The elements, in order.
    public var values: [Bundle.Value]

    public init(_ values: [Bundle.Value] = []) {
        self.values = values
    }

    public init(arrayLiteral values: Bundle.Value...) {
        self.init(values)
    }

    public var isEmpty: Bool {
        values.isEmpty
    }

    /// Read a list, rejecting a null one.
    public init(from reader: inout Parcel.Reader) throws {
        guard let list = try Self.read(from: &reader) else { throw ParcelError.invalidLength(-1) }
        self = list
    }

    public func write(to parcel: inout Parcel) throws {
        try Self.write(self, to: &parcel)
    }

    /// `readArrayList`: `nil` for a null list.
    public static func read(from reader: inout Parcel.Reader) throws -> List? {
        try reader.readArray { try Bundle.Value(from: &$0) }.map(List.init)
    }

    /// `writeList`: `-1` for a null list.
    public static func write(_ list: List?, to parcel: inout Parcel) throws {
        guard let list else {
            parcel.append(Int32(-1))
            return
        }
        parcel.append(Int32(list.values.count))
        for value in list.values { try value.write(to: &parcel) }
    }
}
