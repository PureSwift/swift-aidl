import Binder

/// `android.view.translation.TranslationContext`: which languages to translate
/// between.
///
/// Matches `TranslationContext.writeToParcel` for ``AndroidRelease/current``,
/// from Android 12, which added it: the two specs as typed objects and the
/// flags. Android 13 adds ``activityId``, with a bit for it at the start and a
/// Boolean before it.
public struct TranslationContext: BinderParcelable, Equatable, Sendable {

    public var sourceSpec: TranslationSpec
    public var targetSpec: TranslationSpec

    /// `FLAG_LOW_LATENCY` (`1`), `FLAG_TRANSLITERATION` (`2`) and
    /// `FLAG_DEFINITIONS` (`4`). Java fails on others.
    public var translationFlags: Int32

    /// The activity to translate. Android 13 and later.
    public var activityId: ActivityId?

    public init(sourceSpec: TranslationSpec, targetSpec: TranslationSpec, translationFlags: Int32 = 0) {
        self.sourceSpec = sourceSpec
        self.targetSpec = targetSpec
        self.translationFlags = translationFlags
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        if release >= .android13 { _ = try reader.readInt32() }
        // Java fails on null.
        guard let source = try reader.readPresent(TranslationSpec.self),
            let target = try reader.readPresent(TranslationSpec.self)
        else { throw ParcelError.invalidLength(0) }
        self.init(sourceSpec: source, targetSpec: target, translationFlags: try reader.readInt32())
        if release >= .android13 { activityId = try reader.readPresent(ActivityId.self) }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        if release >= .android13 { parcel.append(Int32(activityId == nil ? 0 : 0x8)) }
        try parcel.appendPresent(sourceSpec)
        try parcel.appendPresent(targetSpec)
        parcel.append(translationFlags)
        if release >= .android13 { try parcel.appendPresent(activityId) }
    }
}

/// `android.view.translation.TranslationSpec`: a language, and what form the
/// text is in.
///
/// Matches `TranslationSpec.writeToParcel`, unchanged from Android 12, which
/// added it, through 16: the language, the locale as a serialized
/// `android.icu.util.ULocale`, and the format.
public struct TranslationSpec: BinderParcelable, Hashable, Sendable {

    /// The language alone, such as `en`.
    public var language: String

    /// The ICU locale ID, such as `en_US`.
    public var localeId: String

    /// `DATA_FORMAT_TEXT` (`1`).
    public var dataFormat: Int32

    /// A spec for an ICU locale ID, with the language at its start.
    public init(localeId: String, dataFormat: Int32 = 1) {
        self.language = String(localeId.prefix { $0 != "_" && $0 != "-" && $0 != "@" })
        self.localeId = localeId
        self.dataFormat = dataFormat
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let language = try reader.readString(), let name = try reader.readString() else {
            throw ParcelError.invalidLength(-1)
        }
        guard name == SerializedULocale.className else {
            throw ParcelableClassError(expected: SerializedULocale.className, actual: name)
        }
        let localeId = try SerializedULocale.localeId(in: try reader.readBytes() ?? [])
        self.init(localeId: localeId, dataFormat: try reader.readInt32())
        self.language = language
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(language)
        parcel.append(SerializedULocale.className)
        parcel.append(bytes: try SerializedULocale.bytes(localeId: localeId))
        parcel.append(dataFormat)
    }
}

/// What Java's `ObjectOutputStream` writes for an `android.icu.util.ULocale`.
///
/// Its only field that is kept is the ID, so all that comes before the ID's
/// text is the same for every locale.
enum SerializedULocale {

    static let className = "android.icu.util.ULocale"

    /// Not a `ULocale` that this can read or write.
    struct FormatError: Error, Equatable {}

    private static let prefix: [UInt8] =
        [0xAC, 0xED, 0x00, 0x05]  // STREAM_MAGIC, STREAM_VERSION
        + [0x73, 0x72] + utf(className)  // TC_OBJECT, TC_CLASSDESC
        + [0x33, 0x8E, 0xF6, 0x68, 0x46, 0xD0, 0x0B, 0xE1]  // serialVersionUID
        + [0x02, 0x00, 0x01]  // SC_SERIALIZABLE, one field
        + [UInt8(ascii: "L")] + utf("localeID") + [0x74] + utf("Ljava/lang/String;")
        + [0x78, 0x70]  // TC_ENDBLOCKDATA, no superclass
        + [0x74]  // TC_STRING

    /// `writeUTF`: a big-endian `uint16` length, then the text.
    private static func utf(_ text: String) -> [UInt8] {
        let length = UInt16(text.utf8.count)
        return [UInt8(length >> 8), UInt8(length & 0xFF)] + text.utf8
    }

    /// Locale IDs are ASCII, which Java's form of UTF-8 leaves as it is.
    private static func isValid(_ text: some Collection<UInt8>) -> Bool {
        text.count <= Int(UInt16.max) && text.allSatisfy { (1 ..< 0x80).contains($0) }
    }

    static func bytes(localeId: String) throws -> [UInt8] {
        guard isValid(localeId.utf8) else { throw FormatError() }
        return prefix + utf(localeId)
    }

    static func localeId(in bytes: [UInt8]) throws -> String {
        guard bytes.starts(with: prefix), bytes.count >= prefix.count + 2 else { throw FormatError() }
        let text = bytes[(prefix.count + 2)...]
        let length = Int(bytes[prefix.count]) << 8 | Int(bytes[prefix.count + 1])
        guard text.count == length, isValid(text) else { throw FormatError() }
        return String(decoding: text, as: UTF8.self)
    }
}

/// `android.app.assist.ActivityId`: an activity, and the task it is in.
///
/// Matches `ActivityId.writeToParcel`, unchanged from Android 12 through 16.
public struct ActivityId: BinderParcelable, Sendable {

    public var taskId: Int32

    /// The activity's token.
    public var activityToken: (any IBinder)?

    public init(taskId: Int32, activityToken: (any IBinder)?) {
        self.taskId = taskId
        self.activityToken = activityToken
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(taskId: try reader.readInt32(), activityToken: try reader.readStrongBinder())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(taskId)
        parcel.appendStrongBinder(activityToken)
    }
}

extension ActivityId: Equatable {

    /// Equal when they hold the same token object in the same task.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.taskId == rhs.taskId && lhs.activityToken === rhs.activityToken
    }
}
