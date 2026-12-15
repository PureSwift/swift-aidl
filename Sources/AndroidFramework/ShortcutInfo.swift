import Binder

/// `android.content.pm.ShortcutInfo`: an app shortcut.
///
/// Matches `ShortcutInfo.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Changes |
/// |---|---|
/// | 11 | the key fields; then, unless ``flags`` has `FLAG_KEY_FIELDS_ONLY`, the icon, texts, intents, extras, resource names, categories, people, locus ID and icon URI |
/// | 12 | adds the starting theme |
/// | 13 | adds the excluded surfaces and the capability bindings |
///
/// Categories are an `ArraySet`, written here sorted. The capability bindings
/// are a `writeMap` of maps of lists, written sorted by key, with each map and
/// list a length-prefixed `writeValue`.
public struct ShortcutInfo: BinderParcelable, Equatable, Sendable {

    /// `FLAG_KEY_FIELDS_ONLY`: only the key fields are sent.
    public static let keyFieldsOnlyFlag: Int32 = 1 << 4

    public var userId: Int32
    public var id: String
    public var packageName: String?
    public var activity: ComponentName?

    /// `FLAG_*` bits.
    public var flags: Int32 = 0
    public var iconResId: Int32 = 0

    /// Wall-clock milliseconds.
    public var lastChangedTimestamp: Int64 = 0

    /// `DISABLED_REASON_*`.
    public var disabledReason: Int32 = 0

    /// Sent unless ``flags`` has ``keyFieldsOnlyFlag``, as are the fields
    /// that follow.
    public var icon: Icon?
    public var title: CharSequence?
    public var titleResId: Int32 = 0
    public var text: CharSequence?
    public var textResId: Int32 = 0
    public var disabledMessage: CharSequence?
    public var disabledMessageResId: Int32 = 0

    /// Null entries, which Java allows, are dropped, as they are from
    /// ``intentPersistableExtras`` and ``persons``.
    public var intents: [Intent]?
    public var intentPersistableExtras: [PersistableBundle]?
    public var rank: Int32 = 0
    public var extras: PersistableBundle?
    public var bitmapPath: String?
    public var iconResName: String?
    public var titleResName: String?
    public var textResName: String?
    public var disabledMessageResName: String?

    /// Java reads none as `nil`; this reads it as empty.
    public var categories: Set<String> = []
    public var persons: [Person]?
    public var locusId: LocusId?
    public var iconUri: String?

    /// Android 12 added it.
    public var startingThemeResName: String?

    /// `SURFACE_*` bits. Android 13 added it, as it did the next.
    public var excludedSurfaces: Int32 = 0

    /// Parameters by capability, each a map of parameter names to values.
    /// Java reads none as `null`; this reads it as empty.
    public var capabilityBindings: [String: [String: [String]]] = [:]

    public init(userId: Int32, id: String, packageName: String?) {
        self.userId = userId
        self.id = id
        self.packageName = packageName
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        let userId = try reader.readInt32()
        guard let id = try reader.readString8() else { throw ParcelError.invalidLength(-1) }
        self.init(userId: userId, id: id, packageName: try reader.readString8())
        activity = try reader.readParcelable(ComponentName.self)
        flags = try reader.readInt32()
        iconResId = try reader.readInt32()
        lastChangedTimestamp = try reader.readInt64()
        disabledReason = try reader.readInt32()
        guard try reader.readInt32() != 0 else { return }
        icon = try reader.readParcelable(Icon.self)
        title = try reader.readCharSequence()
        titleResId = try reader.readInt32()
        text = try reader.readCharSequence()
        textResId = try reader.readInt32()
        disabledMessage = try reader.readCharSequence()
        disabledMessageResId = try reader.readInt32()
        intents = try reader.readParcelableArray(Intent.self)
        intentPersistableExtras = try reader.readParcelableArray(PersistableBundle.self)
        rank = try reader.readInt32()
        extras = try reader.readParcelable(PersistableBundle.self)
        bitmapPath = try reader.readString8()
        iconResName = try reader.readString8()
        titleResName = try reader.readString8()
        textResName = try reader.readString8()
        disabledMessageResName = try reader.readString8()
        for _ in 0 ..< max(try reader.readInt32(), 0) {
            if let category = try reader.readString8() { categories.insert(category) }
        }
        persons = try reader.readParcelableArray(Person.self)
        locusId = try reader.readParcelable(LocusId.self)
        iconUri = try reader.readString8()
        if release >= .android12 { startingThemeResName = try reader.readString8() }
        guard release >= .android13 else { return }
        excludedSurfaces = try reader.readInt32()
        capabilityBindings = try Self.readCapabilityBindings(&reader)
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(userId)
        parcel.appendString8(id)
        parcel.appendString8(packageName)
        try parcel.appendParcelable(activity)
        parcel.append(flags)
        parcel.append(iconResId)
        parcel.append(lastChangedTimestamp)
        parcel.append(disabledReason)
        guard flags & Self.keyFieldsOnlyFlag == 0 else {
            parcel.append(Int32(0))
            return
        }
        parcel.append(Int32(1))
        try parcel.appendParcelable(icon)
        try parcel.appendCharSequence(title)
        parcel.append(titleResId)
        try parcel.appendCharSequence(text)
        parcel.append(textResId)
        try parcel.appendCharSequence(disabledMessage)
        parcel.append(disabledMessageResId)
        try parcel.appendParcelableArray(intents)
        try parcel.appendParcelableArray(intentPersistableExtras)
        parcel.append(rank)
        try parcel.appendParcelable(extras)
        parcel.appendString8(bitmapPath)
        parcel.appendString8(iconResName)
        parcel.appendString8(titleResName)
        parcel.appendString8(textResName)
        parcel.appendString8(disabledMessageResName)
        parcel.append(Int32(categories.count))
        for category in categories.sorted() { parcel.appendString8(category) }
        try parcel.appendParcelableArray(persons)
        try parcel.appendParcelable(locusId)
        parcel.appendString8(iconUri)
        if release >= .android12 { parcel.appendString8(startingThemeResName) }
        guard release >= .android13 else { return }
        parcel.append(excludedSurfaces)
        Self.writeCapabilityBindings(capabilityBindings, to: &parcel)
    }

    // MARK: - Capability bindings

    /// `VAL_NULL`, `VAL_STRING`, `VAL_MAP` and `VAL_LIST`.
    private static let nullValue: Int32 = -1
    private static let stringValue: Int32 = 0
    private static let mapValue: Int32 = 2
    private static let listValue: Int32 = 11

    /// `writeMap`: a count (`-1` for null, as Java's empty map is), then each
    /// key and value as `writeValue` writes them.
    private static func writeCapabilityBindings(_ bindings: [String: [String: [String]]], to parcel: inout Parcel) {
        guard !bindings.isEmpty else {
            parcel.append(Int32(-1))
            return
        }
        parcel.append(Int32(bindings.count))
        for (capability, parameters) in bindings.sorted(by: { $0.key < $1.key }) {
            writeString(capability, to: &parcel)
            writeLengthPrefixed(mapValue, to: &parcel) { map in
                map.append(Int32(parameters.count))
                for (name, values) in parameters.sorted(by: { $0.key < $1.key }) {
                    writeString(name, to: &map)
                    writeLengthPrefixed(listValue, to: &map) { list in
                        list.append(Int32(values.count))
                        for value in values { writeString(value, to: &list) }
                    }
                }
            }
        }
    }

    private static func writeString(_ string: String, to parcel: inout Parcel) {
        parcel.append(stringValue)
        parcel.append(string)
    }

    /// A `VAL_*` tag, then the length of what follows, as `writeValue` writes
    /// maps and lists since Android 13.
    private static func writeLengthPrefixed(_ type: Int32, to parcel: inout Parcel, _ body: (inout Parcel) -> Void) {
        var value = Parcel()
        body(&value)
        parcel.append(type)
        parcel.append(Int32(value.bytes.count))
        parcel.appendRaw(value.bytes)
    }

    private static func readCapabilityBindings(_ reader: inout Parcel.Reader) throws -> [String: [String: [String]]] {
        var bindings: [String: [String: [String]]] = [:]
        for _ in 0 ..< max(try reader.readInt32(), 0) {
            guard let capability = try readString(&reader) else { continue }
            var parameters: [String: [String]] = [:]
            if var map = try readLengthPrefixed(mapValue, &reader) {
                for _ in 0 ..< max(try map.readInt32(), 0) {
                    let name = try readString(&map)
                    var values: [String] = []
                    if var list = try readLengthPrefixed(listValue, &map) {
                        for _ in 0 ..< max(try list.readInt32(), 0) {
                            if let value = try readString(&list) { values.append(value) }
                        }
                    }
                    if let name { parameters[name] = values }
                }
            }
            bindings[capability] = parameters
        }
        return bindings
    }

    /// A `VAL_STRING` or `VAL_NULL` value.
    private static func readString(_ reader: inout Parcel.Reader) throws -> String? {
        let type = try reader.readInt32()
        if type == nullValue { return nil }
        guard type == stringValue else { throw ShortcutInfoError.unexpectedValue(type) }
        return try reader.readString()
    }

    /// A reader over a length-prefixed value of this type, or `nil` for
    /// `VAL_NULL`.
    private static func readLengthPrefixed(_ type: Int32, _ reader: inout Parcel.Reader) throws -> Parcel.Reader? {
        let actual = try reader.readInt32()
        if actual == nullValue { return nil }
        guard actual == type else { throw ShortcutInfoError.unexpectedValue(actual) }
        let length = try reader.readInt32()
        guard length >= 0 else { throw ParcelError.invalidLength(length) }
        var parcel = Parcel()
        parcel.appendRaw(Array(try reader.read(count: Int(length))))
        return parcel.reader()
    }
}

/// Errors reading a ``ShortcutInfo``.
public enum ShortcutInfoError: Error, Equatable, Sendable {

    /// A capability binding holds this `VAL_*` type where a string, map or
    /// list was expected.
    case unexpectedValue(Int32)
}
