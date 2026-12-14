import Binder

/// `android.view.contentcapture.DataShareRequest`: a request to share data
/// with the content capture service.
///
/// Matches `DataShareRequest.writeToParcel`, unchanged from Android 11
/// through 16: an `int32` of flags that say which fields follow, the
/// package as a string, the locus id with `writeTypedObject` if there is
/// one, then the MIME type as a string.
public struct DataShareRequest: BinderParcelable, Hashable, Sendable {

    public var packageName: String?
    public var locusId: LocusId?
    public var mimeType: String?

    public init(packageName: String?, locusId: LocusId? = nil, mimeType: String?) {
        self.packageName = packageName
        self.locusId = locusId
        self.mimeType = mimeType
    }

    /// The bit that says the locus id follows.
    private static let hasLocusId: Int32 = 0x2

    public init(from reader: inout Parcel.Reader) throws {
        let fields = try reader.readInt32()
        packageName = try reader.readString()
        locusId = fields & Self.hasLocusId != 0 ? try reader.readPresent(LocusId.self) : nil
        mimeType = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(locusId == nil ? 0 : Self.hasLocusId)
        parcel.appendOptionalString(packageName)
        if let locusId { try parcel.appendPresent(locusId) }
        parcel.appendOptionalString(mimeType)
    }
}
