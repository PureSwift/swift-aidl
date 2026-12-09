import Binder

/// `android.print.PrintJobId`: identifies a print job.
///
/// Matches `PrintJobId.writeToParcel`: the id as a `String16`. Java rejects a
/// null id when it reads one, so this does too.
public struct PrintJobId: BinderParcelable, Hashable, Sendable {

    /// The id, a UUID string when the print spooler created it.
    public var value: String

    public init(_ value: String) {
        self.value = value
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let value = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.value = value
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(value)
    }
}
