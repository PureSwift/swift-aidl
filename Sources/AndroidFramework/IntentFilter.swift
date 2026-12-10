import Binder

/// `android.content.IntentFilter`: the intents a component accepts.
///
/// Matches `IntentFilter.writeToParcel` for ``AndroidRelease/current``:
/// `extras` is written from Android 14 and the URI relative filter groups
/// from Android 15. Their count is written whether or not the feature flag
/// that uses them is on.
public struct IntentFilter: BinderParcelable, Equatable, Sendable {

    public var actions: [String] = []
    public var categories: [String]?
    public var dataSchemes: [String]?
    public var staticDataTypes: [String]?
    public var dataTypes: [String]?
    public var mimeGroups: [String]?
    public var dataSchemeSpecificParts: [PatternMatcher] = []
    public var dataAuthorities: [AuthorityEntry] = []
    public var dataPaths: [PatternMatcher] = []
    public var priority: Int32 = 0
    public var hasStaticPartialTypes = false
    public var hasDynamicPartialTypes = false
    public var autoVerify = false

    /// `VISIBILITY_*`.
    public var instantAppVisibility: Int32 = 0

    public var order: Int32 = 0
    public var extras: PersistableBundle?
    public var uriRelativeFilterGroups: [UriRelativeFilterGroup] = []

    public init(actions: [String] = [], categories: [String]? = nil) {
        self.actions = actions
        self.categories = categories
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        actions = try Self.readStrings(from: &reader) ?? []
        categories = try Self.readPresentStrings(from: &reader)
        dataSchemes = try Self.readPresentStrings(from: &reader)
        staticDataTypes = try Self.readPresentStrings(from: &reader)
        dataTypes = try Self.readPresentStrings(from: &reader)
        mimeGroups = try Self.readPresentStrings(from: &reader)
        dataSchemeSpecificParts = try reader.readArray { try PatternMatcher(from: &$0) } ?? []
        dataAuthorities = try reader.readArray { try AuthorityEntry(from: &$0) } ?? []
        dataPaths = try reader.readArray { try PatternMatcher(from: &$0) } ?? []
        priority = try reader.readInt32()
        hasStaticPartialTypes = try reader.readBool()
        hasDynamicPartialTypes = try reader.readBool()
        autoVerify = try reader.readInt32() > 0
        instantAppVisibility = try reader.readInt32()
        order = try reader.readInt32()
        if release >= .android14 { extras = try reader.readPresent(PersistableBundle.self) }
        if release >= .android15 { uriRelativeFilterGroups = try reader.readArray { try UriRelativeFilterGroup(from: &$0) } ?? [] }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendStringArray(actions)
        Self.writePresentStrings(categories, to: &parcel)
        Self.writePresentStrings(dataSchemes, to: &parcel)
        Self.writePresentStrings(staticDataTypes, to: &parcel)
        Self.writePresentStrings(dataTypes, to: &parcel)
        Self.writePresentStrings(mimeGroups, to: &parcel)
        try Self.writeList(dataSchemeSpecificParts, to: &parcel)
        try Self.writeList(dataAuthorities, to: &parcel)
        try Self.writeList(dataPaths, to: &parcel)
        parcel.append(priority)
        parcel.append(hasStaticPartialTypes)
        parcel.append(hasDynamicPartialTypes)
        parcel.append(autoVerify)
        parcel.append(instantAppVisibility)
        parcel.append(order)
        if release >= .android14 { try parcel.appendPresent(extras) }
        if release >= .android15 { try Self.writeList(uriRelativeFilterGroups, to: &parcel) }
    }
}

public extension IntentFilter {

    /// `IntentFilter.AuthorityEntry`: a host and port data URIs must match.
    struct AuthorityEntry: BinderParcelable, Equatable, Sendable {

        /// The host as declared, which may start with `*`.
        public var originalHost: String

        /// The host to match, without a leading `*`.
        public var host: String

        /// Whether subdomains of ``host`` match too.
        public var isWild: Bool

        /// The port, or `-1` for any.
        public var port: Int32

        public init(host: String, port: Int32 = -1) {
            self.originalHost = host
            self.isWild = host.hasPrefix("*")
            self.host = isWild ? String(host.dropFirst()) : host
            self.port = port
        }

        public init(from reader: inout Parcel.Reader) throws {
            guard let originalHost = try reader.readString(), let host = try reader.readString() else {
                throw ParcelError.invalidLength(-1)
            }
            self.originalHost = originalHost
            self.host = host
            self.isWild = try reader.readBool()
            self.port = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(originalHost)
            parcel.append(host)
            parcel.append(isWild)
            parcel.append(port)
        }
    }

    /// `android.content.UriRelativeFilterGroup`: URI parts that together allow
    /// or block a match.
    struct UriRelativeFilterGroup: BinderParcelable, Equatable, Sendable {

        /// `ACTION_ALLOW` (`0`) or `ACTION_BLOCK` (`1`).
        public var action: Int32

        public var filters: [UriRelativeFilter]

        public init(action: Int32, filters: [UriRelativeFilter]) {
            self.action = action
            self.filters = filters
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.action = try reader.readInt32()
            self.filters = try reader.readArray { try UriRelativeFilter(from: &$0) } ?? []
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(action)
            try IntentFilter.writeList(filters, to: &parcel)
        }
    }

    /// `android.content.UriRelativeFilter`: a pattern for a URI's path, query
    /// or fragment.
    struct UriRelativeFilter: BinderParcelable, Equatable, Sendable {

        /// `PATH` (`0`), `QUERY` (`1`) or `FRAGMENT` (`2`).
        public var uriPart: Int32

        /// A ``PatternMatcher/PatternType`` value.
        public var patternType: Int32

        public var filter: String?

        public init(uriPart: Int32, patternType: Int32, filter: String?) {
            self.uriPart = uriPart
            self.patternType = patternType
            self.filter = filter
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(uriPart: try reader.readInt32(), patternType: try reader.readInt32(), filter: try reader.readString())
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(uriPart)
            parcel.append(patternType)
            if let filter { parcel.append(filter) } else { parcel.appendNullString() }
        }
    }
}

private extension IntentFilter {

    /// `writeStringList` / `writeStringArray` of non-null strings.
    static func readStrings(from reader: inout Parcel.Reader) throws -> [String]? {
        try reader.readArray { reader in
            guard let string = try reader.readString() else { throw ParcelError.invalidLength(-1) }
            return string
        }
    }

    /// `1` and a string list, or `0`.
    static func readPresentStrings(from reader: inout Parcel.Reader) throws -> [String]? {
        guard try reader.readInt32() != 0 else { return nil }
        return try readStrings(from: &reader) ?? []
    }

    static func writePresentStrings(_ strings: [String]?, to parcel: inout Parcel) {
        guard let strings else {
            parcel.append(Int32(0))
            return
        }
        parcel.append(Int32(1))
        parcel.appendStringArray(strings)
    }

    /// A count (`0` for none), then each element's fields.
    static func writeList(_ elements: [some BinderParcelable], to parcel: inout Parcel) throws {
        parcel.append(Int32(elements.count))
        for element in elements { try element.write(to: &parcel) }
    }
}
