import Binder

/// `android.credentials.PrepareGetCredentialResponseInternal`: whether there
/// are credentials for a request, and the intent that lets the user pick one.
///
/// Matches `PrepareGetCredentialResponseInternal.writeToParcel`, unchanged
/// from Android 14, which added it, through 16.
public struct PrepareGetCredentialResponseInternal: BinderParcelable, Hashable, Sendable {

    /// The caller may look at the other fields.
    public var hasQueryApiPermission: Bool

    /// Which types of credential there are. Java keeps a set, in hash order;
    /// these are written in the order given.
    public var credentialResultTypes: [String]?

    /// A provider has to be unlocked first.
    public var hasAuthenticationResults = false

    /// There may be some on another device.
    public var hasRemoteResults = false

    /// Or nil if there are none.
    public var pendingIntent: PendingIntent?

    public init(
        hasQueryApiPermission: Bool, credentialResultTypes: [String]? = nil,
        hasAuthenticationResults: Bool = false, hasRemoteResults: Bool = false,
        pendingIntent: PendingIntent? = nil
    ) {
        self.hasQueryApiPermission = hasQueryApiPermission
        self.credentialResultTypes = credentialResultTypes
        self.hasAuthenticationResults = hasAuthenticationResults
        self.hasRemoteResults = hasRemoteResults
        self.pendingIntent = pendingIntent
    }

    public init(from reader: inout Parcel.Reader) throws {
        hasQueryApiPermission = try reader.readBool()
        credentialResultTypes = try reader.readStringValueList()
        hasAuthenticationResults = try reader.readBool()
        hasRemoteResults = try reader.readBool()
        pendingIntent = try reader.readPresent(PendingIntent.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(hasQueryApiPermission)
        try parcel.appendStringValueList(credentialResultTypes)
        parcel.append(hasAuthenticationResults)
        parcel.append(hasRemoteResults)
        try parcel.appendPresent(pendingIntent)
    }
}
