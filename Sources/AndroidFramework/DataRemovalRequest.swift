import Binder

/// `android.view.contentcapture.DataRemovalRequest`: a request to the
/// content capture service to forget data it has from an app.
///
/// Matches `DataRemovalRequest.writeToParcel` for ``AndroidRelease/current``:
/// the package as a string, then whether it is for everything. If it is not,
/// a count follows, then each locus id as `writeValue` writes a ``LocusId``
/// and its flags as an `int32`.
public struct DataRemovalRequest: BinderParcelable, Hashable, Sendable {

    /// `DataRemovalRequest.LocusIdRequest`: a locus id whose data to forget.
    public struct LocusIdRequest: Hashable, Sendable {

        /// `FLAG_IS_PREFIX`: match every locus id that starts with this one.
        public static let flagIsPrefix: Int32 = 1 << 0

        public var locusId: LocusId?
        public var flags: Int32

        public init(locusId: LocusId?, flags: Int32 = 0) {
            self.locusId = locusId
            self.flags = flags
        }
    }

    public var packageName: String?

    /// What to forget, or nil for everything.
    public var locusIdRequests: [LocusIdRequest]?

    public init(packageName: String?, locusIdRequests: [LocusIdRequest]? = nil) {
        self.packageName = packageName
        self.locusIdRequests = locusIdRequests
    }

    public init(from reader: inout Parcel.Reader) throws {
        packageName = try reader.readString()
        guard try !reader.readBool() else { return }
        guard let requests = try reader.readArray({ reader in
            LocusIdRequest(locusId: try reader.readParcelableValue(LocusId.self), flags: try reader.readInt32())
        }) else { throw ParcelError.invalidLength(-1) }
        locusIdRequests = requests
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(packageName)
        parcel.append(locusIdRequests == nil)
        guard let locusIdRequests else { return }
        parcel.append(Int32(locusIdRequests.count))
        for request in locusIdRequests {
            try parcel.appendParcelableValue(request.locusId)
            parcel.append(request.flags)
        }
    }
}
