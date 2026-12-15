import Binder

/// `com.android.ims.internal.uce.presence.PresResInfo`: a contact in a
/// presence list.
///
/// Matches `PresResInfo.writeToParcel`, unchanged from Android 11 through 16:
/// two strings, then the instance with `writeParcelable`.
public struct PresResInfo: BinderParcelable, Hashable, Sendable {

    public var uri: String?
    public var displayName: String?
    public var instanceInfo: PresResInstanceInfo?

    public init(uri: String?, displayName: String? = "", instanceInfo: PresResInstanceInfo? = nil) {
        self.uri = uri
        self.displayName = displayName
        self.instanceInfo = instanceInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        uri = try reader.readString()
        displayName = try reader.readString()
        instanceInfo = try reader.readParcelable(PresResInstanceInfo.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(uri)
        parcel.appendOptionalString(displayName)
        try parcel.appendParcelable(instanceInfo)
    }
}
