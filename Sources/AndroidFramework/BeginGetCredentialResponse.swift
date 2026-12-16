import Binder

/// `android.service.credentials.BeginGetCredentialResponse`: what a
/// credential provider can offer an app.
///
/// Matches `BeginGetCredentialResponse.writeToParcel`, unchanged from Android
/// 14, which added it, through 16.
///
/// Entries that do not fit in the parcel are left with the sender. The arrays
/// then hold those that did, and the methods that start with `all` ask the
/// sender for the rest.
public struct BeginGetCredentialResponse: BinderParcelable, Sendable {

    /// The credentials, for the user to pick from.
    public var credentialEntries: [CredentialEntry]

    /// Unlock the provider, to see more credentials.
    public var authenticationActions: [CredentialProviderAction]

    /// Other things to do in the provider's app.
    public var actions: [CredentialProviderAction]

    /// Picks a credential on another device.
    public var remoteCredentialEntry: RemoteEntry?

    /// The received slices, kept when some entries were left with the sender.
    private var credentialEntriesSlice: ParceledListSlice?
    private var authenticationActionsSlice: ParceledListSlice?
    private var actionsSlice: ParceledListSlice?

    public init(
        credentialEntries: [CredentialEntry] = [], authenticationActions: [CredentialProviderAction] = [],
        actions: [CredentialProviderAction] = [], remoteCredentialEntry: RemoteEntry? = nil
    ) {
        self.credentialEntries = credentialEntries
        self.authenticationActions = authenticationActions
        self.actions = actions
        self.remoteCredentialEntry = remoteCredentialEntry
    }

    /// Whether the sender has entries that did not fit in the parcel.
    public var hasMoreEntries: Bool {
        credentialEntriesSlice != nil || authenticationActionsSlice != nil || actionsSlice != nil
    }

    /// All the ``credentialEntries``, asking the sender for those that did not fit.
    public func allCredentialEntries() async throws -> [CredentialEntry] {
        try await credentialEntriesSlice?.elements(as: CredentialEntry.self) ?? credentialEntries
    }

    /// All the ``authenticationActions``, asking the sender for those that did not fit.
    public func allAuthenticationActions() async throws -> [CredentialProviderAction] {
        try await authenticationActionsSlice?.elements(as: CredentialProviderAction.self) ?? authenticationActions
    }

    /// All the ``actions``, asking the sender for those that did not fit.
    public func allActions() async throws -> [CredentialProviderAction] {
        try await actionsSlice?.elements(as: CredentialProviderAction.self) ?? actions
    }

    public init(from reader: inout Parcel.Reader) throws {
        (credentialEntries, credentialEntriesSlice) = try reader.readParcelableSlice(CredentialEntry.self)
        (authenticationActions, authenticationActionsSlice) = try reader.readParcelableSlice(CredentialProviderAction.self)
        (actions, actionsSlice) = try reader.readParcelableSlice(CredentialProviderAction.self)
        remoteCredentialEntry = try reader.readPresent(RemoteEntry.self)
    }

    /// Entries still with the sender of a received response are not sent on.
    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelableSlice(credentialEntries)
        try parcel.appendParcelableSlice(authenticationActions)
        try parcel.appendParcelableSlice(actions)
        try parcel.appendPresent(remoteCredentialEntry)
    }
}

extension BeginGetCredentialResponse: Equatable {

    /// Equal when their fields are; entries still with a sender are not
    /// compared.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.credentialEntries == rhs.credentialEntries
            && lhs.authenticationActions == rhs.authenticationActions
            && lhs.actions == rhs.actions
            && lhs.remoteCredentialEntry == rhs.remoteCredentialEntry
            && lhs.hasMoreEntries == rhs.hasMoreEntries
    }
}
