import Binder

/// A namespace for the types of `android.credentials.selection`, which the
/// credential picker shows.
public enum CredentialSelection {}

extension CredentialSelection {

    /// `android.credentials.selection.Entry`: a credential or an action for the
    /// user to pick.
    ///
    /// Matches `Entry.writeToParcel`, unchanged from Android 15, which added it,
    /// through 16.
    public struct Entry: BinderParcelable, Equatable, Sendable {

        /// Identifies the entry, with ``subkey``. Java does not allow nil.
        public var key: String?

        /// Java does not allow nil.
        public var subkey: String?

        /// What to show. Java does not allow nil.
        public var slice: Slice?

        public var pendingIntent: PendingIntent?

        /// Extras to add to the intent that is sent once picked.
        public var frameworkExtrasIntent: Intent?

        public init(
            key: String?, subkey: String?, slice: Slice?, pendingIntent: PendingIntent? = nil,
            frameworkExtrasIntent: Intent? = nil
        ) {
            self.key = key
            self.subkey = subkey
            self.slice = slice
            self.pendingIntent = pendingIntent
            self.frameworkExtrasIntent = frameworkExtrasIntent
        }

        public init(from reader: inout Parcel.Reader) throws {
            key = try reader.readString8()
            subkey = try reader.readString8()
            slice = try reader.readPresent(Slice.self)
            pendingIntent = try reader.readPresent(PendingIntent.self)
            frameworkExtrasIntent = try reader.readPresent(Intent.self)
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendString8(key)
            parcel.appendString8(subkey)
            try parcel.appendPresent(slice)
            try parcel.appendPresent(pendingIntent)
            try parcel.appendPresent(frameworkExtrasIntent)
        }
    }
}

extension CredentialSelection {

    /// `android.credentials.selection.AuthenticationEntry`: a credential provider
    /// for the user to unlock.
    ///
    /// Matches `AuthenticationEntry.writeToParcel`, unchanged from Android 15,
    /// which added it, through 16.
    public struct AuthenticationEntry: BinderParcelable, Equatable, Sendable {

        /// Identifies the entry, with ``subkey``. Java does not allow nil.
        public var key: String?

        /// Java does not allow nil.
        public var subkey: String?

        /// `AuthenticationEntry.STATUS_*`: locked (`0`), or unlocked and found
        /// empty, before (`1`) or just now (`2`).
        public var status: Int32 = 0

        /// What to show. Java does not allow nil.
        public var slice: Slice?

        /// Extras to add to the intent that is sent once picked.
        public var frameworkExtrasIntent: Intent?

        public init(
            key: String?, subkey: String?, status: Int32 = 0, slice: Slice?,
            frameworkExtrasIntent: Intent? = nil
        ) {
            self.key = key
            self.subkey = subkey
            self.status = status
            self.slice = slice
            self.frameworkExtrasIntent = frameworkExtrasIntent
        }

        public init(from reader: inout Parcel.Reader) throws {
            key = try reader.readString8()
            subkey = try reader.readString8()
            status = try reader.readInt32()
            slice = try reader.readPresent(Slice.self)
            frameworkExtrasIntent = try reader.readPresent(Intent.self)
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendString8(key)
            parcel.appendString8(subkey)
            parcel.append(status)
            try parcel.appendPresent(slice)
            try parcel.appendPresent(frameworkExtrasIntent)
        }
    }
}

extension CredentialSelection {

    /// `android.credentials.selection.GetCredentialProviderData`: what a
    /// credential provider has for a request.
    ///
    /// Matches `GetCredentialProviderData.writeToParcel`, unchanged from Android
    /// 15, which added it, through 16.
    public struct GetCredentialProviderData: BinderParcelable, Equatable, Sendable {

        /// Such as `"com.example/.Provider"`. Java does not allow nil.
        public var providerFlattenedComponentName: String?

        public var credentialEntries: [Entry] = []

        /// Such as one to open the provider's app.
        public var actionChips: [Entry] = []

        public var authenticationEntries: [AuthenticationEntry] = []

        /// To use a credential from another device.
        public var remoteEntry: Entry?

        public init(
            providerFlattenedComponentName: String?, credentialEntries: [Entry] = [],
            actionChips: [Entry] = [], authenticationEntries: [AuthenticationEntry] = [],
            remoteEntry: Entry? = nil
        ) {
            self.providerFlattenedComponentName = providerFlattenedComponentName
            self.credentialEntries = credentialEntries
            self.actionChips = actionChips
            self.authenticationEntries = authenticationEntries
            self.remoteEntry = remoteEntry
        }

        public init(from reader: inout Parcel.Reader) throws {
            providerFlattenedComponentName = try reader.readString8()
            credentialEntries = try reader.readTypedArray(Entry.self) ?? []
            actionChips = try reader.readTypedArray(Entry.self) ?? []
            authenticationEntries = try reader.readTypedArray(AuthenticationEntry.self) ?? []
            remoteEntry = try reader.readPresent(Entry.self)
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendString8(providerFlattenedComponentName)
            try parcel.appendTypedArray(credentialEntries)
            try parcel.appendTypedArray(actionChips)
            try parcel.appendTypedArray(authenticationEntries)
            try parcel.appendPresent(remoteEntry)
        }
    }
}
