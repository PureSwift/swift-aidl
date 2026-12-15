import Binder

/// `com.android.ims.internal.uce.presence.PresCapInfo`: what a contact can
/// do, as published through presence.
///
/// Matches `PresCapInfo.writeToParcel`, unchanged from Android 11 through 16:
/// the URI as a string, then the ``CapInfo`` with `writeParcelable`.
public struct PresCapInfo: BinderParcelable, Hashable, Sendable {

    /// Such as `"sip:user@example.com"`.
    public var contactUri: String?
    public var capInfo: CapInfo?

    public init(contactUri: String?, capInfo: CapInfo?) {
        self.contactUri = contactUri
        self.capInfo = capInfo
    }

    public init(from reader: inout Parcel.Reader) throws {
        contactUri = try reader.readString()
        capInfo = try reader.readParcelable(CapInfo.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(contactUri)
        try parcel.appendParcelable(capInfo)
    }
}
