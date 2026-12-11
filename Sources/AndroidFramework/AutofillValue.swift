import Binder

/// `android.view.autofill.AutofillValue`: a value that autofill reads from or
/// writes into a view.
///
/// Matches `AutofillValue.writeToParcel`: the type (`View.AUTOFILL_TYPE_*`) as
/// an `int32`, then the value: text as a `CharSequence`, a toggle as an
/// `int32` `0` or `1`, a list index as an `int32`, or a date as an `int64` of
/// milliseconds since 1970.
public enum AutofillValue: BinderParcelable, Hashable, Sendable {

    /// `AUTOFILL_TYPE_TEXT`, for text fields. Styled text cannot be read.
    case text(String)

    /// `AUTOFILL_TYPE_TOGGLE`, for checkboxes and switches.
    case toggle(Bool)

    /// `AUTOFILL_TYPE_LIST`: the index of the selected item.
    case list(Int32)

    /// `AUTOFILL_TYPE_DATE`: milliseconds since 1970.
    case date(Int64)

    /// The `View.AUTOFILL_TYPE_*` constant.
    public var type: Int32 {
        switch self {
        case .text: 1
        case .toggle: 2
        case .list: 3
        case .date: 4
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        let type = try reader.readInt32()
        switch type {
        case 1:
            self = .text(try reader.readCharSequence() ?? "")
        case 2:
            self = .toggle(try reader.readInt32() != 0)
        case 3:
            self = .list(try reader.readInt32())
        case 4:
            self = .date(try reader.readInt64())
        default:
            throw AutofillValueError.unknownType(type)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(type)
        switch self {
        case let .text(text):
            parcel.appendCharSequence(text)
        case let .toggle(isOn):
            parcel.append(Int32(isOn ? 1 : 0))
        case let .list(index):
            parcel.append(index)
        case let .date(milliseconds):
            parcel.append(milliseconds)
        }
    }
}

/// Errors reading an ``AutofillValue``.
public enum AutofillValueError: Error, Equatable, Sendable {

    /// A type Java's constructor rejects with `IllegalArgumentException`.
    case unknownType(Int32)
}
