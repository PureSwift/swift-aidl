import Binder

/// `android.app.search.SearchContext`: what a search session is for. Added in
/// Android 12.
///
/// Matches `SearchContext.writeToParcel`, unchanged from Android 12 through
/// 16: the result types and timeout as `int32`s, the package as a string,
/// then the extras as a ``Bundle``.
public struct SearchContext: BinderParcelable, Equatable, Sendable {

    /// The kinds of result wanted, as `SearchTarget.RESULT_TYPE_*` bits.
    public var resultTypes: Int32
    public var timeoutMillis: Int32
    public var packageName: String?
    public var extras: Bundle?

    public init(resultTypes: Int32, timeoutMillis: Int32, packageName: String? = nil, extras: Bundle? = nil) {
        self.resultTypes = resultTypes
        self.timeoutMillis = timeoutMillis
        self.packageName = packageName
        self.extras = extras
    }

    public init(from reader: inout Parcel.Reader) throws {
        resultTypes = try reader.readInt32()
        timeoutMillis = try reader.readInt32()
        packageName = try reader.readString()
        extras = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(resultTypes)
        parcel.append(timeoutMillis)
        parcel.appendOptionalString(packageName)
        try parcel.appendBundle(extras)
    }
}
