import Binder

/// `android.content.ClipData`: clipboard, drag and drop, or shared content.
///
/// Matches `ClipData.writeToParcel` for ``AndroidRelease/current``: the
/// ``ClipDescription``, a marker and the icon `Bitmap` in place when there is
/// one, then the item count and each ``Item``:
///
/// | Android | Item fields |
/// |---|---|
/// | 11 | text, HTML text, intent and URI, each object behind a marker |
/// | 12 | the same as typed objects, then the activity info and text links |
/// | 15 | adds the intent sender, after the intent |
///
/// Text is a plain `CharSequence`; styled text cannot be read. An ``Intent``
/// carrying clip data writes it with the release this type follows, not
/// ``Intent/layout``, which does not distinguish Android 11 from 12.
public struct ClipData: BinderParcelable, Equatable, Sendable {

    public var description: ClipDescription
    public var icon: Bitmap?
    public var items: [Item]

    public init(description: ClipDescription, items: [Item] = [], icon: Bitmap? = nil) {
        self.description = description
        self.items = items
        self.icon = icon
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        let description = try ClipDescription(from: &reader)
        let icon = try reader.readInt32() != 0 ? try Bitmap(from: &reader) : nil
        var items: [Item] = []
        for _ in 0 ..< max(try reader.readInt32(), 0) {
            items.append(try Self.readItem(from: &reader, release))
        }
        self.init(description: description, items: items, icon: icon)
    }

    @inline(never)
    private static func readItem(from reader: inout Parcel.Reader, _ release: AndroidRelease) throws -> Item {
        var item = Item(text: try reader.readCharSequence())
        item.htmlText = try reader.readString8()
        item.intent = try reader.readPresent(Intent.self)
        try readRest(of: &item, from: &reader, release)
        return item
    }

    /// The fields after the intent, read apart so that clips nested in intents
    /// take little stack.
    @inline(never)
    private static func readRest(
        of item: inout Item, from reader: inout Parcel.Reader, _ release: AndroidRelease
    ) throws {
        if release >= .android15 { item.intentSender = try reader.readPresent(IntentSender.self) }
        item.uri = try reader.readPresent(Uri.self)
        if release >= .android12 {
            item.activityInfos = try readActivityInfo(from: &reader)
            item.textLinks = try reader.readPresent(TextLinks.self)
        }
    }

    @inline(never)
    private static func readActivityInfo(from reader: inout Parcel.Reader) throws -> [ActivityInfo] {
        try reader.readInt32() != 0 ? [try ActivityInfo(from: &reader)] : []
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try description.write(to: &parcel)
        if let icon {
            parcel.append(Int32(1))
            try icon.write(to: &parcel)
        } else {
            parcel.append(Int32(0))
        }
        parcel.append(Int32(items.count))
        for item in items {
            parcel.appendCharSequence(item.text)
            parcel.appendString8(item.htmlText)
            try parcel.appendPresent(item.intent)
            if release >= .android15 { try parcel.appendPresent(item.intentSender) }
            try parcel.appendPresent(item.uri)
            if release >= .android12 {
                try parcel.appendPresent(item.activityInfo)
                try parcel.appendPresent(item.textLinks)
            }
        }
    }

    /// `ClipData.Item`: one piece of the clip.
    public struct Item: Equatable, Sendable {

        public var text: String?
        public var htmlText: String?
        public var intent: Intent?

        /// Android 15 added it.
        public var intentSender: IntentSender?
        public var uri: Uri?

        /// The activity that handles ``intent``, which the system sets on
        /// clips it sends. Android 12 added it, as it did the next.
        public var activityInfo: ActivityInfo? {
            get { activityInfos.first }
            set { activityInfos = newValue.map { [$0] } ?? [] }
        }

        /// An array, since it is large and an item can be inside its own intent.
        fileprivate var activityInfos: [ActivityInfo] = []
        public var textLinks: TextLinks?

        public init(text: String? = nil, htmlText: String? = nil, intent: Intent? = nil, uri: Uri? = nil) {
            self.text = text
            self.htmlText = htmlText
            self.intent = intent
            self.uri = uri
        }
    }
}

/// Why a ``ClipData`` could not be read.
public enum ClipDataError: Error, Equatable, Sendable {

    /// An entity confidence in a ``ClipDescription`` was not a `float`.
    case unexpectedConfidence(String)
}
