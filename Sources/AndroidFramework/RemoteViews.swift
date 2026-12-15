import Binder

/// `android.widget.RemoteViews`: a view hierarchy another process shows, as a
/// layout of the sending app and the changes to make to it. Home screen
/// widgets and custom notification layouts are made of these.
///
/// Matches `RemoteViews.writeToParcel` for ``AndroidRelease/current``:
///
/// - Android 12 added layouts by size, view IDs, the widget provider's
///   instance ID and ten kinds of ``Action``;
/// - Android 13 writes an application once per parcel and refers back to it,
///   where before a nested layout left out the one it shares with its parent;
/// - Android 15 added the collection cache and drawing instructions.
///
/// Nothing in the parcel gives the length of an action, so one that cannot be
/// read, such as one setting styled text, makes the whole value unreadable.
public struct RemoteViews: BinderParcelable, Equatable, Sendable {

    /// What to show.
    public indirect enum Content: Equatable, Sendable {

        case layout(Layout)

        /// One for each orientation.
        case orientations(landscape: RemoteViews, portrait: RemoteViews)

        /// At most 16, from which the one that best fits the space is shown.
        /// Each has an ``Layout/idealSize``. Android 12 added it.
        case sizes([RemoteViews])
    }

    /// A layout resource and the changes to make to it.
    public struct Layout: Equatable, Sendable {

        /// The app whose resources the layout is in. Required on Android 13
        /// and 14.
        public var application: ApplicationInfo? {
            get { applications.first }
            set { applications = newValue.map { [$0] } ?? [] }
        }

        /// Kept in an array, since it is large and layouts are read and written
        /// recursively, where each copy would be on the stack.
        var applications: [ApplicationInfo] = []

        /// The size in dp this is meant for, when it is one of
        /// ``Content/sizes(_:)``. Not written otherwise. Android 12 added it.
        public var idealSize: Size?

        public var layoutId: Int32

        /// The ID to give the layout's root view, `-1` for its own. Android 12
        /// added it.
        public var viewId: Int32 = -1

        /// The layout for light backgrounds, or `0`.
        public var lightBackgroundLayoutId: Int32 = 0

        /// Run in order once the layout is inflated.
        public var actions: [Action]

        public init(application: ApplicationInfo?, layoutId: Int32, actions: [Action] = []) {
            self.layoutId = layoutId
            self.actions = actions
            self.application = application
        }
    }

    /// `android.util.SizeF`.
    public struct Size: Hashable, Sendable {
        public var width: Float
        public var height: Float

        public init(width: Float, height: Float) {
            self.width = width
            self.height = height
        }
    }

    /// `RemoteViews.RemoteCollectionItems`, which Android 12 added: the views
    /// of a list, grid or other collection, each with an ID.
    public struct RemoteCollectionItems: Equatable, Sendable {

        public struct Item: Equatable, Sendable {
            public var id: Int64
            public var views: RemoteViews

            public init(id: Int64, views: RemoteViews) {
                self.id = id
                self.views = views
            }
        }

        public var items: [Item]

        /// Whether an ID always stands for the same item.
        public var hasStableIds = false

        /// The most different layouts the items will ever use.
        public var viewTypeCount: Int32

        public init(_ items: [Item] = [], viewTypeCount: Int32 = 1) {
            self.items = items
            self.viewTypeCount = viewTypeCount
        }
    }

    /// Items the system fetched from a `RemoteViewsService` ahead of time, for
    /// the ``Action/setCollection(viewId:source:intentId:isReplacedIntoAction:)``
    /// with the same intent ID.
    public struct CachedCollection: Equatable, Sendable {
        public var intentId: Int32
        public var intentUri: String?
        public var items: RemoteCollectionItems

        public init(intentId: Int32, intentUri: String?, items: RemoteCollectionItems) {
            self.intentId = intentId
            self.intentUri = intentUri
            self.items = items
        }
    }

    public var content: Content

    /// `FLAG_*` bits: `1` reapply disallowed, `2` collection child, `4` use
    /// the layout for light backgrounds.
    public var applyFlags: Int32 = 0

    /// Identifies the widget provider these came from, `-1` for none. Android
    /// 12 added it.
    public var providerInstanceId: Int64 = -1

    /// Whether ``Action/setDrawInstructions(_:)`` is among the actions.
    /// Android 15 added it.
    public var hasDrawInstructions = false

    /// Only written for the outermost views, which hold it for the ones
    /// inside. Android 15 added it.
    public var collectionCache: [CachedCollection] = []

    public init(_ content: Content) {
        self.content = content
    }

    public init(application: ApplicationInfo?, layoutId: Int32, actions: [Action] = []) {
        self.init(.layout(Layout(application: application, layoutId: layoutId, actions: actions)))
    }

    /// The application of the layout, of the portrait one, or of the smallest.
    public var application: ApplicationInfo? {
        applications.first
    }

    private var applications: [ApplicationInfo] {
        switch content {
        case let .layout(layout): layout.applications
        case let .orientations(_, portrait): portrait.applications
        case let .sizes(views): views.min { $0.idealArea < $1.idealArea }?.applications ?? []
        }
    }

    private var idealArea: Float {
        guard case let .layout(layout) = content, let size = layout.idealSize else { return .infinity }
        return size.width * size.height
    }

    public init(from reader: inout Parcel.Reader) throws {
        self = try Self.squashing(reading: &reader) { try Self.readRoot(from: &$0, depth: 0).views }
    }

    public func write(to parcel: inout Parcel) throws {
        var bitmaps = [Bitmap]()
        collectBitmaps(into: &bitmaps)
        try Self.squashing(writing: &parcel) {
            try write(to: &$0, bitmaps: bitmaps, isRoot: true, inherited: [])
        }
    }
}

/// A ``RemoteViews`` that cannot be read or written.
public enum RemoteViewsError: Error, Equatable, Sendable {

    /// An action tag ``AndroidRelease/current`` does not have. Read, it cannot
    /// be skipped; written, Java would reject it.
    case unsupportedAction(Int32)

    /// A value type ``AndroidRelease/current`` does not have, or one that has
    /// no night mode version.
    case unsupportedValueType(Int32)

    /// A kind of ``RemoteViews/Content`` ``AndroidRelease/current`` does not
    /// have.
    case unsupportedMode(Int32)

    /// A layout without an application, on Android 13 or 14.
    case missingApplication

    /// More than 16 views in ``RemoteViews/Content/sizes(_:)``.
    case tooManySizes(Int)

    /// Views nested more than ``RemoteViews/maximumDepth`` deep.
    case nestedTooDeeply
}

// MARK: - Wire format

extension RemoteViews {

    private enum Mode {
        static let layout: Int32 = 0
        static let orientations: Int32 = 1
        static let sizes: Int32 = 2
    }

    /// Java allows ten levels of nested views, counting afresh inside each
    /// collection. Counting them together bounds what a sender can make the
    /// reader recurse.
    static let maximumDepth = 20

    /// Java's `MAX_INIT_VIEW_COUNT`.
    private static let maximumSizes = 16

    /// `Parcel.allowSquashing`, which `RemoteViews` uses from Android 13.
    private static func squashing<Result>(
        reading reader: inout Parcel.Reader, _ body: (inout Parcel.Reader) throws -> Result
    ) throws -> Result {
        guard AndroidRelease.current >= .android13 else { return try body(&reader) }
        return try Squashing.$reading.withValue(Squashing.reading ?? Squashing.ReadScope()) { try body(&reader) }
    }

    private static func squashing(writing parcel: inout Parcel, _ body: (inout Parcel) throws -> Void) throws {
        guard AndroidRelease.current >= .android13 else { return try body(&parcel) }
        try Squashing.$writing.withValue(Squashing.writing ?? Squashing.WriteScope()) { try body(&parcel) }
    }

    /// Outermost views, which carry the bitmaps of everything inside them, and
    /// those bitmaps.
    static func readRoot(
        from reader: inout Parcel.Reader, depth: Int
    ) throws -> (views: RemoteViews, bitmaps: [Bitmap?]) {
        let mode = try reader.readInt32()
        let bitmaps = try reader.readArray { try $0.readPresent(Bitmap.self) } ?? []
        var cache = [CachedCollection]()
        if AndroidRelease.current >= .android15 {
            cache = try reader.readArray { reader in
                CachedCollection(
                    intentId: try reader.readInt32(), intentUri: try reader.readString8(),
                    items: try RemoteCollectionItems(from: &reader, bitmaps: bitmaps, depth: depth + 1)
                )
            } ?? []
        }
        var views = try RemoteViews(mode: mode, from: &reader, bitmaps: bitmaps, inherited: [], depth: depth)
        views.collectionCache = cache
        return (views, bitmaps)
    }

    /// Views inside others, whose bitmaps are in `bitmaps`.
    init(
        childFrom reader: inout Parcel.Reader, bitmaps: [Bitmap?], inherited: [ApplicationInfo], depth: Int
    ) throws {
        let mode = try reader.readInt32()
        try self.init(mode: mode, from: &reader, bitmaps: bitmaps, inherited: inherited, depth: depth)
    }

    private init(
        mode: Int32, from reader: inout Parcel.Reader, bitmaps: [Bitmap?], inherited: [ApplicationInfo], depth: Int
    ) throws {
        guard depth <= Self.maximumDepth else { throw RemoteViewsError.nestedTooDeeply }
        let release = AndroidRelease.current
        switch mode {
        case Mode.layout:
            self.init(.layout(try Layout(from: &reader, bitmaps: bitmaps, inherited: inherited, depth: depth)))
        case Mode.sizes where release >= .android12:
            let count = try reader.readInt32()
            guard count >= 0 else { throw ParcelError.invalidLength(count) }
            guard count <= Self.maximumSizes else { throw RemoteViewsError.tooManySizes(Int(count)) }
            var views = [RemoteViews]()
            for _ in 0 ..< count {
                views.append(try RemoteViews(
                    childFrom: &reader, bitmaps: bitmaps, inherited: views.last?.applications ?? inherited,
                    depth: depth + 1
                ))
            }
            self.init(.sizes(views))
        case Mode.orientations:
            let landscape = try RemoteViews(
                childFrom: &reader, bitmaps: bitmaps, inherited: inherited, depth: depth + 1
            )
            let portrait = try RemoteViews(
                childFrom: &reader, bitmaps: bitmaps, inherited: landscape.applications, depth: depth + 1
            )
            self.init(.orientations(landscape: landscape, portrait: portrait))
        default:
            throw RemoteViewsError.unsupportedMode(mode)
        }
        applyFlags = try reader.readInt32()
        if release >= .android12 { providerInstanceId = try reader.readInt64() }
        if release >= .android15 { hasDrawInstructions = try reader.readBool() }
    }

    /// - Parameters:
    ///   - bitmaps: Those of the outermost views.
    ///   - inherited: The application a layout may leave out before Android 13,
    ///     if any.
    func write(to parcel: inout Parcel, bitmaps: [Bitmap], isRoot: Bool, inherited: [ApplicationInfo]) throws {
        let release = AndroidRelease.current
        switch content {
        case .layout: parcel.append(Mode.layout)
        case .orientations: parcel.append(Mode.orientations)
        case .sizes:
            guard release >= .android12 else { throw RemoteViewsError.unsupportedMode(Mode.sizes) }
            parcel.append(Mode.sizes)
        }
        if isRoot {
            try parcel.appendTypedArray(bitmaps)
            if release >= .android15 {
                parcel.append(Int32(collectionCache.count))
                for collection in collectionCache {
                    parcel.append(collection.intentId)
                    parcel.appendString8(collection.intentUri)
                    try collection.items.write(to: &parcel, bitmaps: bitmaps)
                }
            }
        }
        switch content {
        case let .layout(layout):
            try layout.write(to: &parcel, bitmaps: bitmaps, isRoot: isRoot, inherited: inherited)
        case let .sizes(views):
            guard views.count <= Self.maximumSizes else { throw RemoteViewsError.tooManySizes(views.count) }
            parcel.append(Int32(views.count))
            var previous = inherited
            for view in views {
                try view.write(to: &parcel, bitmaps: bitmaps, isRoot: false, inherited: previous)
                previous = view.applications
            }
        case let .orientations(landscape, portrait):
            try landscape.write(to: &parcel, bitmaps: bitmaps, isRoot: false, inherited: inherited)
            try portrait.write(to: &parcel, bitmaps: bitmaps, isRoot: false, inherited: landscape.applications)
        }
        parcel.append(applyFlags)
        if release >= .android12 { parcel.append(providerInstanceId) }
        if release >= .android15 { parcel.append(hasDrawInstructions) }
    }

    /// The layouts in here, outside any action.
    private var layouts: [Layout] {
        switch content {
        case let .layout(layout): [layout]
        case let .orientations(landscape, portrait): landscape.layouts + portrait.layouts
        case let .sizes(views): views.flatMap(\.layouts)
        }
    }

    /// Add the distinct bitmaps that are written with the outermost views.
    func collectBitmaps(into bitmaps: inout [Bitmap]) {
        for action in layouts.flatMap(\.actions) { action.collectBitmaps(into: &bitmaps) }
        guard AndroidRelease.current >= .android15 else { return }
        for item in collectionCache.flatMap(\.items.items) { item.views.collectBitmaps(into: &bitmaps) }
    }

    /// The intents the actions set, in the order they are written. Those inside
    /// an `Intent` or a ``Bundle`` are not found.
    public var pendingIntents: [PendingIntent] {
        collectionCache.flatMap(\.items.items).flatMap(\.views.pendingIntents)
            + layouts.flatMap(\.actions).flatMap(\.pendingIntents)
    }
}

extension RemoteViews.Layout {

    init(
        from reader: inout Parcel.Reader, bitmaps: [Bitmap?], inherited: [ApplicationInfo], depth: Int
    ) throws {
        let release = AndroidRelease.current
        applications = try Self.readApplication(from: &reader, inherited: inherited)
        if release >= .android12, try reader.readInt32() != 0 {
            idealSize = RemoteViews.Size(width: try reader.readFloat(), height: try reader.readFloat())
        }
        layoutId = try reader.readInt32()
        if release >= .android12 { viewId = try reader.readInt32() }
        lightBackgroundLayoutId = try reader.readInt32()
        actions = []
        for _ in 0 ..< max(0, try reader.readInt32()) {
            actions.append(try RemoteViews.Action(
                from: &reader, bitmaps: bitmaps, applications: applications, depth: depth
            ))
        }
    }

    // Not inlined, to keep the application off the stack while reading actions.
    @inline(never)
    private static func readApplication(
        from reader: inout Parcel.Reader, inherited: [ApplicationInfo]
    ) throws -> [ApplicationInfo] {
        let release = AndroidRelease.current
        if release >= .android13, release < .android15 { return [try ApplicationInfo(from: &reader)] }
        if let application = try reader.readPresent(ApplicationInfo.self) { return [application] }
        return release < .android13 ? inherited : []
    }

    @inline(never)
    private func writeApplication(to parcel: inout Parcel, isRoot: Bool, inherited: [ApplicationInfo]) throws {
        let release = AndroidRelease.current
        if release >= .android13, release < .android15 {
            guard let application else { throw RemoteViewsError.missingApplication }
            try application.write(to: &parcel)
        } else if release < .android13, !isRoot, applications == inherited {
            parcel.append(Int32(0))
        } else {
            try parcel.appendPresent(application)
        }
    }

    func write(to parcel: inout Parcel, bitmaps: [Bitmap], isRoot: Bool, inherited: [ApplicationInfo]) throws {
        let release = AndroidRelease.current
        try writeApplication(to: &parcel, isRoot: isRoot, inherited: inherited)
        if release >= .android12 {
            if !isRoot, let idealSize {
                parcel.append(Int32(1))
                parcel.appendFloat(idealSize.width)
                parcel.appendFloat(idealSize.height)
            } else {
                parcel.append(Int32(0))
            }
        }
        parcel.append(layoutId)
        if release >= .android12 { parcel.append(viewId) }
        parcel.append(lightBackgroundLayoutId)
        parcel.append(Int32(actions.count))
        for action in actions { try action.write(to: &parcel, bitmaps: bitmaps, applications: applications) }
    }
}

// MARK: - Collections

extension RemoteViews.RemoteCollectionItems: BinderParcelable {

    public init(from reader: inout Parcel.Reader) throws {
        try self.init(from: &reader, bitmaps: nil, depth: 0)
    }

    public func write(to parcel: inout Parcel) throws {
        try write(to: &parcel, bitmaps: nil)
    }

    /// - Parameter bitmaps: Those of the views the items are attached to, if any.
    init(from reader: inout Parcel.Reader, bitmaps: [Bitmap?]?, depth: Int) throws {
        self = try RemoteViews.squashing(reading: &reader) { reader in
            AndroidRelease.current >= .android13
                ? try Self(sharedFrom: &reader, bitmaps: bitmaps, depth: depth)
                : try Self(separateFrom: &reader, depth: depth)
        }
    }

    func write(to parcel: inout Parcel, bitmaps: [Bitmap]?) throws {
        try RemoteViews.squashing(writing: &parcel) { parcel in
            if AndroidRelease.current >= .android13 {
                try writeShared(to: &parcel, bitmaps: bitmaps)
            } else {
                try writeSeparate(to: &parcel)
            }
        }
    }

    /// Android 12, where each item is written as outermost views.
    private init(separateFrom reader: inout Parcel.Reader, depth: Int) throws {
        let count = try reader.readInt32()
        let ids = try reader.readInt64Array() ?? []
        guard Int(count) == ids.count else { throw ParcelError.invalidLength(count) }
        let viewCount = try reader.readInt32()
        guard viewCount == count else { throw ParcelError.invalidLength(viewCount) }
        var items = [Item]()
        for id in ids {
            let marker = try reader.readInt32()
            guard marker != 0 else { throw ParcelError.invalidLength(marker) }
            items.append(Item(id: id, views: try RemoteViews.readRoot(from: &reader, depth: depth).views))
        }
        self.init(items)
        hasStableIds = try reader.readBool()
        viewTypeCount = try reader.readInt32()
    }

    private func writeSeparate(to parcel: inout Parcel) throws {
        parcel.append(Int32(items.count))
        parcel.appendInt64Array(items.map(\.id))
        try parcel.appendTypedArray(items.map(\.views))
        parcel.append(hasStableIds)
        parcel.append(viewTypeCount)
    }

    /// Android 13 and later, where the items share the bitmaps of the views
    /// they are attached to, or of the first item.
    private init(sharedFrom reader: inout Parcel.Reader, bitmaps: [Bitmap?]?, depth: Int) throws {
        let hasStableIds = try reader.readBool()
        let viewTypeCount = try reader.readInt32()
        let count = try reader.readInt32()
        let ids = try reader.readInt64Array() ?? []
        guard Int(count) == ids.count else { throw ParcelError.invalidLength(count) }
        let isAttached = try reader.readBool()
        guard !isAttached || bitmaps != nil else { throw ParcelError.invalidLength(1) }
        var shared = isAttached ? bitmaps : nil
        var items = [Item]()
        for id in ids {
            if let shared {
                items.append(Item(
                    id: id,
                    views: try RemoteViews(childFrom: &reader, bitmaps: shared, inherited: [], depth: depth)
                ))
            } else {
                let first = try RemoteViews.readRoot(from: &reader, depth: depth)
                shared = first.bitmaps
                items.append(Item(id: id, views: first.views))
            }
        }
        self.init(items, viewTypeCount: viewTypeCount)
        self.hasStableIds = hasStableIds
    }

    private func writeShared(to parcel: inout Parcel, bitmaps: [Bitmap]?) throws {
        parcel.append(hasStableIds)
        parcel.append(viewTypeCount)
        parcel.append(Int32(items.count))
        parcel.appendInt64Array(items.map(\.id))
        parcel.append(bitmaps != nil)
        var shared = bitmaps ?? []
        if bitmaps == nil {
            for item in items { item.views.collectBitmaps(into: &shared) }
        }
        for (index, item) in items.enumerated() {
            try item.views.write(
                to: &parcel, bitmaps: shared, isRoot: bitmaps == nil && index == 0, inherited: []
            )
        }
    }
}
