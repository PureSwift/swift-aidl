import Binder

/// `android.app.search.Query`: a query for the system's search service.
/// Android 12 added it.
///
/// Matches `Query.writeToParcel`: the input as a `String16`, the timestamp in
/// milliseconds, then the extras as a nullable `Bundle`.
public struct Query: BinderParcelable, Equatable, Sendable {

    public var input: String

    /// When the query was made, in milliseconds since boot.
    public var timestampMillis: Int64

    public var extras: Bundle?

    public init(input: String, timestampMillis: Int64, extras: Bundle? = nil) {
        self.input = input
        self.timestampMillis = timestampMillis
        self.extras = extras
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let input = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.init(input: input, timestampMillis: try reader.readInt64(), extras: try reader.readBundle())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(input)
        parcel.append(timestampMillis)
        try parcel.appendBundle(extras)
    }
}
