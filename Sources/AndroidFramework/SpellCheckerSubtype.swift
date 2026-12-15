import Binder

/// `android.view.textservice.SpellCheckerSubtype`: a language a spell checker
/// supports.
///
/// Matches `SpellCheckerSubtype.writeToParcel`, unchanged from Android 11
/// through 16: the name resource as an `int32`, three strings, then the id as
/// an `int32`.
public struct SpellCheckerSubtype: BinderParcelable, Hashable, Sendable {

    public var nameResourceId: Int32

    /// Such as `"en_US"`. Deprecated in favor of ``languageTag``.
    public var locale: String?

    /// A BCP 47 tag, such as `"en-US"`.
    public var languageTag: String?

    /// Comma-separated `key=value` pairs.
    public var extraValue: String?

    /// `0` for none.
    public var subtypeId: Int32

    public init(
        nameResourceId: Int32, locale: String?, languageTag: String? = "", extraValue: String? = "",
        subtypeId: Int32 = 0
    ) {
        self.nameResourceId = nameResourceId
        self.locale = locale
        self.languageTag = languageTag
        self.extraValue = extraValue
        self.subtypeId = subtypeId
    }

    public init(from reader: inout Parcel.Reader) throws {
        nameResourceId = try reader.readInt32()
        locale = try reader.readString()
        languageTag = try reader.readString()
        extraValue = try reader.readString()
        subtypeId = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(nameResourceId)
        parcel.appendOptionalString(locale)
        parcel.appendOptionalString(languageTag)
        parcel.appendOptionalString(extraValue)
        parcel.append(subtypeId)
    }
}
