import Binder

/// `android.net.Uri`: a URI reference, as text.
///
/// Every Java `Uri` subclass writes a type id and then the whole URI as a
/// UTF-8 `String8`, and every one reads back from that text, so this keeps
/// the text and writes it as a `StringUri` (type `1`). Reading accepts all
/// three kinds; type `0`, a null `Uri`, is rejected, since Java would read
/// `null` there.
public struct Uri: BinderParcelable, Hashable, Sendable, ExpressibleByStringLiteral, CustomStringConvertible {

    /// The URI, such as `"content://com.example/items/1"`.
    public var string: String

    public init(_ string: String) {
        self.string = string
    }

    public init(stringLiteral value: String) {
        self.init(value)
    }

    public var description: String {
        string
    }

    public init(from reader: inout Parcel.Reader) throws {
        let type = try reader.readInt32()
        guard (1 ... 3).contains(type), let string = try reader.readString8() else {
            throw ParcelError.invalidLength(type)
        }
        self.string = string
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(1))  // StringUri.TYPE_ID
        parcel.appendString8(string)
    }
}
