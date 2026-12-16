import Binder

/// `android.service.credentials.BeginCreateCredentialResponse`: where a
/// credential provider could save a new credential.
///
/// Matches `BeginCreateCredentialResponse.writeToParcel`, unchanged from
/// Android 14, which added it, through 16.
///
/// Entries that do not fit in the parcel are left with the sender.
/// ``createEntries`` then holds those that did, and ``allCreateEntries()``
/// asks the sender for the rest.
public struct BeginCreateCredentialResponse: BinderParcelable, Sendable {

    /// The places to save it, for the user to pick from.
    public var createEntries: [CreateEntry]

    /// Saves it on another device.
    public var remoteCreateEntry: RemoteEntry?

    /// The received slice, kept when some entries were left with the sender.
    private var createEntriesSlice: ParceledListSlice?

    public init(createEntries: [CreateEntry] = [], remoteCreateEntry: RemoteEntry? = nil) {
        self.createEntries = createEntries
        self.remoteCreateEntry = remoteCreateEntry
    }

    /// Whether the sender has entries that did not fit in the parcel.
    public var hasMoreEntries: Bool {
        createEntriesSlice != nil
    }

    /// All the ``createEntries``, asking the sender for those that did not fit.
    public func allCreateEntries() async throws -> [CreateEntry] {
        try await createEntriesSlice?.elements(as: CreateEntry.self) ?? createEntries
    }

    public init(from reader: inout Parcel.Reader) throws {
        (createEntries, createEntriesSlice) = try reader.readParcelableSlice(CreateEntry.self)
        remoteCreateEntry = try reader.readPresent(RemoteEntry.self)
    }

    /// Entries still with the sender of a received response are not sent on.
    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelableSlice(createEntries)
        try parcel.appendPresent(remoteCreateEntry)
    }
}

extension BeginCreateCredentialResponse: Equatable {

    /// Equal when their fields are; entries still with a sender are not
    /// compared.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.createEntries == rhs.createEntries
            && lhs.remoteCreateEntry == rhs.remoteCreateEntry
            && lhs.hasMoreEntries == rhs.hasMoreEntries
    }
}
