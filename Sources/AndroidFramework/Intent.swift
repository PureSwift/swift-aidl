import Binder
import Synchronization

/// `android.content.Intent`: a description of an operation to perform.
///
/// Matches `Intent.writeToParcel`. An intent has no length prefix and its
/// fields have changed between Android releases, so the layout used follows
/// ``AndroidRelease/current``, or ``layout`` when set, which should match the
/// Android version of the process on the other side. In order:
///
/// | Field | Wire form | Since |
/// |---|---|---|
/// | `action` | `String8` | |
/// | `data` | `Uri` type id and text, or `0` for none | |
/// | `type`, `identifier` | `String8` each | |
/// | `flags` | `int32` | |
/// | `extendedFlags` | `int32` | Android 15 |
/// | `package` | `String8` | |
/// | `component` | `ComponentName`, or a null `String16` for none | |
/// | `sourceBounds` | `1` and a `Rect`, or `0` | |
/// | `categories` | count, then each as `String8` | |
/// | `selector` | `1` and an `Intent`, or `0` | |
/// | clip data | `1` and a `ClipData`, or `0` | |
/// | `contentUserHint` | `int32` | |
/// | `extras` | a `Bundle`, or `-1` for none | |
/// | `originalIntent` | `1` and an `Intent`, or `0` | Android 13 |
/// | `creatorToken` | `1`, a binder and nested keys, or `0` | Android 16 |
///
/// The clip data follows ``AndroidRelease/current`` rather than ``layout``;
/// see ``ClipData``.
public struct Intent: BinderParcelable, Sendable, Equatable {

    /// The general action, such as `"android.intent.action.VIEW"`.
    public var action: String?

    /// The data to operate on.
    public var data: Uri?

    /// The MIME type of the data.
    public var type: String?

    /// Distinguishes otherwise equal intents, without affecting resolution.
    public var identifier: String?

    /// `FLAG_*` bits.
    public var flags: Int32

    /// `EXTENDED_FLAG_*` bits. Written from Android 15.
    public var extendedFlags: Int32

    /// Limits resolution to this application package.
    public var package: String?

    /// The explicit component to run.
    public var component: ComponentName?

    /// Where on screen the intent was started from.
    public var sourceBounds: Rect?

    /// `CATEGORY_*` names, in the order they are written.
    public var categories: [String]

    /// Content the intent grants access to, such as shared files.
    public var clipData: ClipData?

    /// The user whose content URIs the intent refers to; `-2`, the default, is
    /// the current user.
    public var contentUserHint: Int32

    /// Additional values.
    public var extras: Bundle?

    /// The creator token Android 16 attaches to guard against intent
    /// redirection. Written from Android 16.
    public var creatorToken: CreatorToken?

    /// Holds `selector` and `originalIntent`, which are intents themselves.
    private var nested: [Slot: Intent] = [:]

    public init(
        action: String? = nil,
        data: Uri? = nil,
        type: String? = nil,
        identifier: String? = nil,
        flags: Int32 = 0,
        extendedFlags: Int32 = 0,
        package: String? = nil,
        component: ComponentName? = nil,
        sourceBounds: Rect? = nil,
        categories: [String] = [],
        selector: Intent? = nil,
        clipData: ClipData? = nil,
        contentUserHint: Int32 = -2,
        extras: Bundle? = nil,
        originalIntent: Intent? = nil,
        creatorToken: CreatorToken? = nil
    ) {
        self.action = action
        self.data = data
        self.type = type
        self.identifier = identifier
        self.flags = flags
        self.extendedFlags = extendedFlags
        self.package = package
        self.component = component
        self.sourceBounds = sourceBounds
        self.categories = categories
        self.clipData = clipData
        self.contentUserHint = contentUserHint
        self.extras = extras
        self.creatorToken = creatorToken
        self.selector = selector
        self.originalIntent = originalIntent
    }

    /// An intent used, in place of this one, to choose what to run.
    public var selector: Intent? {
        get { nested[.selector] }
        set { nested[.selector] = newValue }
    }

    /// The intent this one was derived from. Written from Android 13.
    public var originalIntent: Intent? {
        get { nested[.originalIntent] }
        set { nested[.originalIntent] = newValue }
    }

    public init(from reader: inout Parcel.Reader) throws {
        self = try Nesting.deeper(&reader) { try Self(contentsFrom: &$0) }
    }

    private init(contentsFrom reader: inout Parcel.Reader) throws {
        // In parts, so that nested intents take little stack.
        self.init()
        try readStart(from: &reader)
        if try reader.readInt32() != 0 { try readNested(.selector, from: &reader) }
        if try reader.readInt32() != 0 { try readClipData(from: &reader) }
        contentUserHint = try reader.readInt32()
        extras = try Self.readBundle(from: &reader)
        let layout = Layout.current
        if layout >= .android13, try reader.readInt32() != 0 { try readNested(.originalIntent, from: &reader) }
        if layout >= .android16, try reader.readInt32() != 0 { creatorToken = try CreatorToken(from: &reader) }
    }

    @inline(never)
    private mutating func readNested(_ slot: Slot, from reader: inout Parcel.Reader) throws {
        nested[slot] = try Intent(from: &reader)
    }

    @inline(never)
    private mutating func readClipData(from reader: inout Parcel.Reader) throws {
        clipData = try ClipData(from: &reader)
    }

    /// The fields before the selector.
    @inline(never)
    private mutating func readStart(from reader: inout Parcel.Reader) throws {
        let layout = Layout.current
        action = try reader.readString8()
        data = try Self.readUri(from: &reader)
        type = try reader.readString8()
        identifier = try reader.readString8()
        flags = try reader.readInt32()
        if layout >= .android15 { extendedFlags = try reader.readInt32() }
        package = try reader.readString8()
        component = try reader.readComponentName()
        if try reader.readInt32() != 0 { sourceBounds = try Rect(from: &reader) }
        let categoryCount = try reader.readInt32()
        for _ in 0 ..< max(categoryCount, 0) {
            guard let category = try reader.readString8() else { throw ParcelError.invalidLength(-1) }
            categories.append(category)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let layout = Layout.current
        parcel.appendString8(action)
        if let data { try data.write(to: &parcel) } else { parcel.append(Int32(0)) }
        parcel.appendString8(type)
        parcel.appendString8(identifier)
        parcel.append(flags)
        if layout >= .android15 { parcel.append(extendedFlags) }
        parcel.appendString8(package)
        try parcel.appendComponentName(component)
        try Self.writePresent(sourceBounds, to: &parcel)
        parcel.append(Int32(categories.count))
        for category in categories { parcel.appendString8(category) }
        try Self.writePresent(selector, to: &parcel)
        try Self.writePresent(clipData, to: &parcel)
        parcel.append(contentUserHint)
        if let extras { try extras.write(to: &parcel) } else { parcel.append(Int32(-1)) }
        if layout >= .android13 { try Self.writePresent(originalIntent, to: &parcel) }
        if layout >= .android16 { try Self.writePresent(creatorToken, to: &parcel) }
    }

    private enum Slot: Hashable, Sendable {
        case selector
        case originalIntent
    }
}

// MARK: - Layout

public extension Intent {

    /// Which Android release's `Intent` layout to read and write.
    enum Layout: Int, Comparable, Sendable, CaseIterable {

        /// Android 11 and 12 (API 30–32).
        case android11 = 30

        /// Android 13 and 14 (API 33–34): adds `originalIntent`.
        case android13 = 33

        /// Android 15 (API 35): adds `extendedFlags`.
        case android15 = 35

        /// Android 16 (API 36) and later, as AOSP `main` writes it: adds the
        /// creator token.
        case android16 = 36

        /// The layout for an Android API level, or `nil` before Android 11,
        /// whose intents wrote UTF-16 strings.
        public init?(apiLevel: Int) {
            guard let layout = Self.allCases.last(where: { $0.rawValue <= apiLevel }) else { return nil }
            self = layout
        }

        public static func < (lhs: Layout, rhs: Layout) -> Bool {
            lhs.rawValue < rhs.rawValue
        }

        /// The layout this process reads and writes intents with: the one
        /// for ``AndroidRelease/current`` unless set here.
        static var current: Layout {
            get {
                if let scoped { return scoped }
                if let release = AndroidRelease.scoped { return Layout(release) }
                return Layout(rawValue: storage.load(ordering: .relaxed)) ?? Layout(AndroidRelease.current)
            }
            set { storage.store(newValue.rawValue, ordering: .relaxed) }
        }

        /// The layout an Android release uses.
        public init(_ release: AndroidRelease) {
            self = Layout(apiLevel: release.rawValue)!
        }

        /// Overrides ``current`` for one task, for tests.
        @TaskLocal static var scoped: Layout?
    }

    /// The layout intents are read and written with. See ``Layout``.
    ///
    /// It follows ``AndroidRelease/current`` until set.
    static var layout: Layout {
        get { Layout.current }
        set { Layout.current = newValue }
    }
}

/// `0` until ``Intent/layout`` is set.
private let storage = Atomic<Int>(0)

// MARK: - Creator token

public extension Intent {

    /// `Intent.CreatorTokenInfo`: identifies the app that created an intent,
    /// and the intents nested in its extras, so the system can tell whether it
    /// was redirected.
    struct CreatorToken: BinderParcelable, Sendable, Equatable {

        /// The token the system issued.
        public var token: (any IBinder)?

        /// The extras holding nested intents.
        public var nestedIntentKeys: [NestedIntentKey]

        public init(token: (any IBinder)?, nestedIntentKeys: [NestedIntentKey] = []) {
            self.token = token
            self.nestedIntentKeys = nestedIntentKeys
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.token = try reader.readStrongBinder()
            let count = try reader.readInt32()
            var keys = [NestedIntentKey]()
            for _ in 0 ..< max(count, 0) {
                let type = try reader.readInt32()
                guard let key = try reader.readString8() else { throw ParcelError.invalidLength(-1) }
                keys.append(NestedIntentKey(type: type, key: key, index: try reader.readInt32()))
            }
            self.nestedIntentKeys = keys
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendStrongBinder(token)
            parcel.append(Int32(nestedIntentKeys.count))
            for key in nestedIntentKeys {
                parcel.append(key.type)
                parcel.appendString8(key.key)
                parcel.append(key.index)
            }
        }

        /// Equal when the keys are and the tokens are the same object.
        public static func == (lhs: CreatorToken, rhs: CreatorToken) -> Bool {
            lhs.token.map(ObjectIdentifier.init) == rhs.token.map(ObjectIdentifier.init)
                && lhs.nestedIntentKeys == rhs.nestedIntentKeys
        }
    }

    /// `Intent.NestedIntentKey`: where in the extras a nested intent is.
    struct NestedIntentKey: Hashable, Sendable {

        /// What holds it, such as an extra or a `ClipData` item.
        public var type: Int32

        /// The extra's key.
        public var key: String

        /// Its position, when the extra is an array or list.
        public var index: Int32

        public init(type: Int32, key: String, index: Int32) {
            self.type = type
            self.key = key
            self.index = index
        }
    }
}

// MARK: - Fields

private extension Intent {

    /// `Uri.CREATOR`, where type `0` is no URI.
    static func readUri(from reader: inout Parcel.Reader) throws -> Uri? {
        var peek = reader
        guard try peek.readInt32() != 0 else {
            reader = peek
            return nil
        }
        return try Uri(from: &reader)
    }

    /// `readBundle`, where `-1` is no bundle.
    static func readBundle(from reader: inout Parcel.Reader) throws -> Bundle? {
        var peek = reader
        guard try peek.readInt32() != -1 else {
            reader = peek
            return nil
        }
        return try Bundle(from: &reader)
    }

    /// `1` and the value, or `0`.
    static func writePresent(_ value: (some BinderParcelable)?, to parcel: inout Parcel) throws {
        guard let value else {
            parcel.append(Int32(0))
            return
        }
        parcel.append(Int32(1))
        try value.write(to: &parcel)
    }
}
