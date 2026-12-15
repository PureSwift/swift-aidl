import Binder

/// `android.app.Person`: someone a notification or shortcut is about.
///
/// Matches `Person.writeToParcel`, unchanged from Android 11 through 16: the
/// name, a marker and the icon in place when there is one, the URI, the key,
/// then whether they are important and whether they are a bot.
public struct Person: BinderParcelable, Equatable, Sendable {

    public var name: CharSequence?
    public var icon: Icon?

    /// A `tel:`, `mailto:` or contacts URI.
    public var uri: String?

    /// Unique to the app.
    public var key: String?
    public var isImportant: Bool = false
    public var isBot: Bool = false

    public init(name: CharSequence?, key: String? = nil, uri: String? = nil) {
        self.name = name
        self.key = key
        self.uri = uri
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(name: try reader.readCharSequence())
        if try reader.readInt32() != 0 { icon = try Icon(from: &reader) }
        uri = try reader.readString()
        key = try reader.readString()
        isImportant = try reader.readBool()
        isBot = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendCharSequence(name)
        if let icon {
            parcel.append(Int32(1))
            try icon.write(to: &parcel)
        } else {
            parcel.append(Int32(0))
        }
        parcel.appendOptionalString(uri)
        parcel.appendOptionalString(key)
        parcel.append(isImportant)
        parcel.append(isBot)
    }
}
