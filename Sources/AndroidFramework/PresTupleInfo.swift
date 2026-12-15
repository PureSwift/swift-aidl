import Binder

/// `com.android.ims.internal.uce.presence.PresTupleInfo`: a feature that a
/// contact publishes.
///
/// Matches `PresTupleInfo.writeToParcel` for ``AndroidRelease/current``: the
/// strings in the order of the properties. Android 12 adds the version.
public struct PresTupleInfo: BinderParcelable, Hashable, Sendable {

    public var featureTag: String?
    public var contactUri: String?

    /// As in the presence document.
    public var timestamp: String?

    /// Not written before Android 12.
    public var version: String?

    public init(featureTag: String?, contactUri: String?, timestamp: String? = "", version: String? = "") {
        self.featureTag = featureTag
        self.contactUri = contactUri
        self.timestamp = timestamp
        self.version = version
    }

    public init(from reader: inout Parcel.Reader) throws {
        featureTag = try reader.readString()
        contactUri = try reader.readString()
        timestamp = try reader.readString()
        version = AndroidRelease.current >= .android12 ? try reader.readString() : ""
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(featureTag)
        parcel.appendOptionalString(contactUri)
        parcel.appendOptionalString(timestamp)
        if AndroidRelease.current >= .android12 { parcel.appendOptionalString(version) }
    }
}
