import Binder

/// `android.view.accessibility.AccessibilityNodeInfo`: a view, as an
/// accessibility service sees it.
///
/// Matches `AccessibilityNodeInfo.writeToParcel` for
/// ``AndroidRelease/current``: an `int64` with a bit for each field that does
/// not have its default value, then those fields in order. Releases that add a
/// field move the bits of those after it:
///
/// | Release | Added |
/// |---|---|
/// | 13 | ``uniqueId``, and the titles of ``CollectionItemInfo`` |
/// | 14 | ``minimumMillisecondsBetweenContentChanges``, ``boundsInWindow`` and ``containerTitle`` |
/// | 15 | the item counts of ``CollectionInfo`` |
/// | 16 | ``labeledByIds``, ``supplementalDescription``, ``selection``, ``checked`` and ``expandedState`` |
///
/// Views are named by node IDs, which ``nodeId(view:virtualDescendant:)``
/// makes.
public struct AccessibilityNodeInfo: BinderParcelable, Equatable, Sendable {

    /// No node.
    public static let undefinedNodeId = nodeId(view: .max, virtualDescendant: .max)

    /// The root of a window.
    public static let rootNodeId = nodeId(view: .max - 1, virtualDescendant: -1)

    /// `makeNodeId`: names a view, or a part of one that its
    /// `AccessibilityNodeProvider` made up. `-1` is the view itself.
    public static func nodeId(view: Int32, virtualDescendant: Int32 = -1) -> Int64 {
        Int64(virtualDescendant) << 32 | Int64(view)
    }

    /// The node may not be changed, as for any given to a service.
    public var isSealed = false

    public var sourceNodeId = undefinedNodeId

    /// The window's ID, or `-1`.
    public var windowId: Int32 = -1

    public var parentNodeId = undefinedNodeId

    /// The view this one is a label for.
    public var labelForId = undefinedNodeId

    /// The view that is this one's label. From Android 16, the last of
    /// ``labeledByIds``.
    public var labeledById = undefinedNodeId

    /// Android 16 and later.
    public var labeledByIds: [Int64] = []

    /// The views for a screen reader to visit after and before this one.
    public var traversalBefore = undefinedNodeId
    public var traversalAfter = undefinedNodeId

    /// How long a service should wait between changes to the content. Android
    /// 14 and later.
    public var minimumMillisecondsBetweenContentChanges: Int64 = 0

    /// Identifies the connection to ask for other nodes, in the service's own
    /// process, or `-1`.
    public var connectionId: Int32 = -1

    public var childNodeIds: [Int64] = []

    public var boundsInParent = Rect()
    public var boundsInScreen = Rect()

    /// Android 14 and later.
    public var boundsInWindow = Rect()

    public var actions: [Action] = []

    /// The most characters the view takes, or `-1`.
    public var maxTextLength: Int32 = -1

    /// `MOVEMENT_GRANULARITY_*`.
    public var movementGranularities: Int32 = 0

    public var properties: Properties = []

    public var packageName: CharSequence?
    public var className: CharSequence?
    public var text: CharSequence?
    public var hintText: CharSequence?
    public var error: CharSequence?
    public var stateDescription: CharSequence?
    public var contentDescription: CharSequence?

    /// Android 16 and later.
    public var supplementalDescription: CharSequence?

    public var paneTitle: CharSequence?
    public var tooltipText: CharSequence?

    /// Android 14 and later.
    public var containerTitle: CharSequence?

    /// `package:id/name`.
    public var viewIdResourceName: String?

    /// Android 13 and later.
    public var uniqueId: String?

    /// Where the selected text starts and ends, or `-1`.
    public var textSelectionStart: Int32 = -1
    public var textSelectionEnd: Int32 = -1

    /// `InputType.TYPE_*`.
    public var inputType: Int32 = 0

    /// `View.ACCESSIBILITY_LIVE_REGION_*`.
    public var liveRegion: Int32 = 0

    public var drawingOrderInParent: Int32 = 0

    /// What `refreshWithExtraData` can ask for.
    public var extraDataKeys: [String]?

    public var extras: Bundle?
    public var rangeInfo: RangeInfo?
    public var collectionInfo: CollectionInfo?
    public var collectionItemInfo: CollectionItemInfo?

    /// The views that take touches on parts of this one.
    public var touchDelegates: [TouchDelegate] = []

    public var extraRenderingInfo: ExtraRenderingInfo?

    /// Tokens that join this to a node in an embedded window, such as a
    /// `SurfaceView`'s.
    public var leashedChild: (any IBinder)? {
        get { childLeash.binder }
        set { childLeash.binder = newValue }
    }

    public var leashedParent: (any IBinder)? {
        get { parentLeash.binder }
        set { parentLeash.binder = newValue }
    }

    public var leashedParentNodeId = undefinedNodeId

    /// Text selected across several views. Android 16 and later.
    public var selection: Selection?

    /// `CHECKED_STATE_*`: not checked (`0`), checked (`1`) or partly (`2`).
    /// Android 16 and later; ``Properties/checked`` is separate.
    public var checked: Int32 = 0

    /// `EXPANDED_STATE_*`. Android 16 and later.
    public var expandedState: Int32 = 0

    private var childLeash = Leash()
    private var parentLeash = Leash()

    /// Equal to another that holds the same object.
    private struct Leash: Equatable, Sendable {
        var binder: (any IBinder)?

        static func == (lhs: Self, rhs: Self) -> Bool { lhs.binder === rhs.binder }
    }

    public init() {}
}

// MARK: - Parts

extension AccessibilityNodeInfo {

    /// `BOOLEAN_PROPERTY_*`.
    public struct Properties: OptionSet, Hashable, Sendable {

        public var rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        public static let checkable = Self(rawValue: 1 << 0)
        public static let checked = Self(rawValue: 1 << 1)
        public static let focusable = Self(rawValue: 1 << 2)
        public static let focused = Self(rawValue: 1 << 3)
        public static let selected = Self(rawValue: 1 << 4)
        public static let clickable = Self(rawValue: 1 << 5)
        public static let longClickable = Self(rawValue: 1 << 6)
        public static let enabled = Self(rawValue: 1 << 7)
        public static let password = Self(rawValue: 1 << 8)
        public static let scrollable = Self(rawValue: 1 << 9)
        public static let accessibilityFocused = Self(rawValue: 1 << 10)
        public static let visibleToUser = Self(rawValue: 1 << 11)
        public static let editable = Self(rawValue: 1 << 12)
        public static let opensPopup = Self(rawValue: 1 << 13)
        public static let dismissable = Self(rawValue: 1 << 14)
        public static let multiLine = Self(rawValue: 1 << 15)
        public static let contentInvalid = Self(rawValue: 1 << 16)
        public static let contextClickable = Self(rawValue: 1 << 17)
        public static let importantForAccessibility = Self(rawValue: 1 << 18)
        public static let screenReaderFocusable = Self(rawValue: 1 << 19)
        public static let showingHint = Self(rawValue: 1 << 20)
        public static let heading = Self(rawValue: 1 << 21)
        public static let textEntryKey = Self(rawValue: 1 << 22)

        /// Android 13 and later.
        public static let textSelectable = Self(rawValue: 1 << 23)

        /// Android 14 and later.
        public static let requestsInitialFocus = Self(rawValue: 1 << 24)
        public static let dataSensitive = Self(rawValue: 1 << 25)

        /// Android 15 and later.
        public static let granularScrolling = Self(rawValue: 1 << 26)

        /// Android 16 and later.
        public static let fieldRequired = Self(rawValue: 1 << 27)
    }

    /// `AccessibilityNodeInfo.AccessibilityAction`: something a service can do
    /// to the view.
    ///
    /// A node writes its release's standard actions as bits when they have no
    /// label, and others with their ID and label. The bits are not the same on
    /// every release.
    public struct Action: BinderParcelable, Hashable, Sendable {

        /// The ID of a resource for an app's own actions and the standard ones
        /// since Android 6, and before that `ACTION_*`.
        public var id: Int32

        /// What to call it, such as "archive".
        public var label: CharSequence?

        public init(id: Int32, label: CharSequence? = nil) {
            self.id = id
            self.label = label
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(id: try reader.readInt32(), label: try reader.readCharSequence())
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(id)
            try parcel.appendCharSequence(label)
        }

        public static let focus = Self(id: 1 << 0)
        public static let clearFocus = Self(id: 1 << 1)
        public static let select = Self(id: 1 << 2)
        public static let clearSelection = Self(id: 1 << 3)
        public static let click = Self(id: 1 << 4)
        public static let longClick = Self(id: 1 << 5)
        public static let accessibilityFocus = Self(id: 1 << 6)
        public static let clearAccessibilityFocus = Self(id: 1 << 7)
        public static let nextAtMovementGranularity = Self(id: 1 << 8)
        public static let previousAtMovementGranularity = Self(id: 1 << 9)
        public static let nextHTMLElement = Self(id: 1 << 10)
        public static let previousHTMLElement = Self(id: 1 << 11)
        public static let scrollForward = Self(id: 1 << 12)
        public static let scrollBackward = Self(id: 1 << 13)
        public static let copy = Self(id: 1 << 14)
        public static let paste = Self(id: 1 << 15)
        public static let cut = Self(id: 1 << 16)
        public static let setSelection = Self(id: 1 << 17)
        public static let expand = Self(id: 1 << 18)
        public static let collapse = Self(id: 1 << 19)
        public static let dismiss = Self(id: 1 << 20)
        public static let setText = Self(id: 1 << 21)
        public static let showOnScreen = Self(id: 0x0102_0036)
        public static let scrollToPosition = Self(id: 0x0102_0037)
        public static let scrollUp = Self(id: 0x0102_0038)
        public static let scrollLeft = Self(id: 0x0102_0039)
        public static let scrollDown = Self(id: 0x0102_003A)
        public static let scrollRight = Self(id: 0x0102_003B)
        public static let contextClick = Self(id: 0x0102_003C)
        public static let setProgress = Self(id: 0x0102_003D)
        public static let moveWindow = Self(id: 0x0102_0042)
        public static let showTooltip = Self(id: 0x0102_0044)
        public static let hideTooltip = Self(id: 0x0102_0045)
        public static let pageUp = Self(id: 0x0102_0046)
        public static let pageDown = Self(id: 0x0102_0047)
        public static let pageLeft = Self(id: 0x0102_0048)
        public static let pageRight = Self(id: 0x0102_0049)
        public static let pressAndHold = Self(id: 0x0102_004A)
        public static let imeEnter = Self(id: 0x0102_0054)

        /// Android 12L and later.
        public static let dragStart = Self(id: 0x0102_0055)
        public static let dragDrop = Self(id: 0x0102_0056)
        public static let dragCancel = Self(id: 0x0102_0057)

        /// Android 13 and later.
        public static let showTextSuggestions = Self(id: 0x0102_0058)

        /// Android 14 and later.
        public static let scrollInDirection = Self(id: 0x0102_005E)

        /// Android 16 and later. The ID is the provisional one that Android
        /// 16's first release has.
        public static let setExtendedSelection = Self(id: 0x01B2_0001)

        /// The IDs of the release's standard actions, each at the place of its
        /// bit: the order in which Java's class creates them.
        static var standardIds: [Int32] {
            let release = AndroidRelease.current
            var actions: [Self] = (0 ..< 22).map { Self(id: 1 << $0) }
            actions += [showOnScreen, scrollToPosition]
            if release >= .android14 { actions.append(scrollInDirection) }
            actions += [
                scrollUp, scrollLeft, scrollDown, scrollRight, pageUp, pageDown, pageLeft, pageRight, contextClick,
                setProgress, moveWindow, showTooltip, hideTooltip, pressAndHold, imeEnter,
            ]
            if release >= .android12L { actions += [dragStart, dragDrop, dragCancel] }
            if release >= .android13 { actions.append(showTextSuggestions) }
            if release >= .android16 { actions.append(setExtendedSelection) }
            return actions.map(\.id)
        }
    }

    /// `AccessibilityNodeInfo.RangeInfo`: the value of a slider or progress
    /// bar.
    public struct RangeInfo: Hashable, Sendable {

        /// `RANGE_TYPE_*`.
        public var type: Int32

        public var minimum: Float
        public var maximum: Float
        public var current: Float

        public init(type: Int32, minimum: Float, maximum: Float, current: Float) {
            self.type = type
            self.minimum = minimum
            self.maximum = maximum
            self.current = current
        }
    }

    /// `AccessibilityNodeInfo.CollectionInfo`: the shape of a list or grid.
    public struct CollectionInfo: Hashable, Sendable {

        /// `-1` when not known.
        public var rowCount: Int32
        public var columnCount: Int32

        public var isHierarchical: Bool

        /// `SELECTION_MODE_*`.
        public var selectionMode: Int32

        /// `-1` when not known. Android 15 and later.
        public var itemCount: Int32 = -1
        public var importantForAccessibilityItemCount: Int32 = -1

        public init(rowCount: Int32, columnCount: Int32, isHierarchical: Bool = false, selectionMode: Int32 = 0) {
            self.rowCount = rowCount
            self.columnCount = columnCount
            self.isHierarchical = isHierarchical
            self.selectionMode = selectionMode
        }
    }

    /// `AccessibilityNodeInfo.CollectionItemInfo`: where an item is in a list
    /// or grid.
    public struct CollectionItemInfo: Hashable, Sendable {

        public var rowIndex: Int32
        public var rowSpan: Int32
        public var columnIndex: Int32
        public var columnSpan: Int32
        public var isHeading = false
        public var isSelected = false

        /// Android 13 and later.
        public var rowTitle: String?
        public var columnTitle: String?

        public init(rowIndex: Int32, rowSpan: Int32 = 1, columnIndex: Int32, columnSpan: Int32 = 1) {
            self.rowIndex = rowIndex
            self.rowSpan = rowSpan
            self.columnIndex = columnIndex
            self.columnSpan = columnSpan
        }
    }

    /// One of a `TouchDelegateInfo`'s targets.
    public struct TouchDelegate: Hashable, Sendable {

        /// The part of the node that takes the touches.
        public var region: Region

        /// The view they go to.
        public var accessibilityId: Int64

        public init(region: Region, accessibilityId: Int64) {
            self.region = region
            self.accessibilityId = accessibilityId
        }
    }

    /// `AccessibilityNodeInfo.ExtraRenderingInfo`: details for checking a
    /// layout, when asked for.
    public struct ExtraRenderingInfo: Hashable, Sendable {

        /// The layout parameters' width and height.
        public var layoutSize: LayoutSize?

        /// `-1` when not known.
        public var textSizeInPixels: Float = -1

        /// `TypedValue.COMPLEX_UNIT_*`, or `-1`.
        public var textSizeUnit: Int32 = -1

        public init(layoutSize: LayoutSize? = nil) {
            self.layoutSize = layoutSize
        }

        /// `android.util.Size`.
        public struct LayoutSize: Hashable, Sendable {
            public var width: Int32
            public var height: Int32

            public init(width: Int32, height: Int32) {
                self.width = width
                self.height = height
            }
        }
    }

    /// `AccessibilityNodeInfo.Selection`: from one place in a view's text to
    /// another, maybe in another view.
    public struct Selection: Hashable, Sendable {

        public var start: Position
        public var end: Position

        public init(start: Position, end: Position) {
            self.start = start
            self.end = end
        }

        /// `AccessibilityNodeInfo.SelectionPosition`.
        public struct Position: Hashable, Sendable {
            public var offset: Int32
            public var sourceNodeId: Int64

            public init(offset: Int32, sourceNodeId: Int64) {
                self.offset = offset
                self.sourceNodeId = sourceNodeId
            }
        }
    }
}

// MARK: - Writing

extension AccessibilityNodeInfo {

    /// The fields a node has, in order, and how to write those that are set.
    private struct Fields {

        var bits: Int64 = 0
        var count: Int64 = 0
        var writes: [(inout Parcel) throws -> Void] = []

        mutating func add(_ isSet: Bool, _ write: @escaping (inout Parcel) throws -> Void) {
            if isSet {
                bits |= 1 << count
                writes.append(write)
            }
            count += 1
        }

        mutating func add(_ value: Int32, unless default: Int32) {
            add(value != `default`) { $0.append(value) }
        }

        mutating func add(_ value: Int64, unless default: Int64 = undefinedNodeId) {
            add(value != `default`) { $0.append(value) }
        }

        mutating func add(_ values: [Int64]) {
            add(!values.isEmpty) { $0.appendInt64Array(values) }
        }

        /// Not in the order a `Rect` writes itself.
        mutating func add(_ rect: Rect) {
            add(rect != Rect()) { parcel in
                for value in [rect.top, rect.bottom, rect.left, rect.right] { parcel.append(value) }
            }
        }

        mutating func add(_ text: CharSequence?) {
            add(text != nil) { try $0.appendCharSequence(text) }
        }

        mutating func add(_ string: String?) {
            add(string != nil) { $0.append(string ?? "") }
        }

        mutating func add(_ binder: (any IBinder)?) {
            add(binder != nil) { $0.appendStrongBinder(binder) }
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        var fields = Fields()
        fields.add(isSealed) { $0.append(true) }
        fields.add(sourceNodeId)
        fields.add(windowId, unless: -1)
        fields.add(parentNodeId)
        fields.add(labelForId)
        fields.add(labeledById)
        if release >= .android16 { fields.add(labeledByIds) }
        fields.add(traversalBefore)
        fields.add(traversalAfter)
        if release >= .android14 { fields.add(minimumMillisecondsBetweenContentChanges, unless: 0) }
        fields.add(connectionId, unless: -1)
        fields.add(childNodeIds)
        fields.add(boundsInParent)
        fields.add(boundsInScreen)
        if release >= .android14 { fields.add(boundsInWindow) }
        fields.add(!actions.isEmpty) { try writeActions(to: &$0) }
        fields.add(maxTextLength, unless: -1)
        fields.add(movementGranularities, unless: 0)
        fields.add(properties.rawValue, unless: 0)
        fields.add(packageName)
        fields.add(className)
        fields.add(text)
        fields.add(hintText)
        fields.add(error)
        fields.add(stateDescription)
        fields.add(contentDescription)
        if release >= .android16 { fields.add(supplementalDescription) }
        fields.add(paneTitle)
        fields.add(tooltipText)
        if release >= .android14 { fields.add(containerTitle) }
        fields.add(viewIdResourceName)
        if release >= .android13 { fields.add(uniqueId) }
        fields.add(textSelectionStart, unless: -1)
        fields.add(textSelectionEnd, unless: -1)
        fields.add(inputType, unless: 0)
        fields.add(liveRegion, unless: 0)
        fields.add(drawingOrderInParent, unless: 0)
        fields.add(extraDataKeys != nil) { $0.appendStringArray(extraDataKeys) }
        fields.add(extras != nil) { try $0.appendBundle(extras) }
        fields.add(rangeInfo != nil) { rangeInfo?.write(to: &$0) }
        fields.add(collectionInfo != nil) { collectionInfo?.write(to: &$0, release: release) }
        fields.add(collectionItemInfo != nil) { collectionItemInfo?.write(to: &$0, release: release) }
        fields.add(!touchDelegates.isEmpty) { parcel in
            parcel.append(Int32(touchDelegates.count))
            for delegate in touchDelegates {
                try delegate.region.write(to: &parcel)
                parcel.append(delegate.accessibilityId)
            }
        }
        fields.add(extraRenderingInfo != nil) { try extraRenderingInfo?.write(to: &$0) }
        fields.add(leashedChild)
        fields.add(leashedParent)
        fields.add(leashedParentNodeId)
        if release >= .android16 {
            fields.add(selection != nil) { parcel in
                guard let selection else { return }
                for position in [selection.start, selection.end] {
                    parcel.append(position.offset)
                    parcel.append(position.sourceNodeId)
                }
            }
            fields.add(checked, unless: 0)
            fields.add(expandedState, unless: 0)
        }
        parcel.append(fields.bits)
        for write in fields.writes { try write(&parcel) }
    }

    /// The standard actions with no label as bits, then a count and the rest.
    private func writeActions(to parcel: inout Parcel) throws {
        let standard = Action.standardIds
        var bits: Int64 = 0
        var others = [Action]()
        for action in actions {
            if action.label?.string.isEmpty ?? true, let bit = standard.firstIndex(of: action.id) {
                bits |= 1 << Int64(bit)
            } else {
                others.append(action)
            }
        }
        parcel.append(bits)
        parcel.append(Int32(others.count))
        for action in others { try action.write(to: &parcel) }
    }
}

// MARK: - Reading

extension AccessibilityNodeInfo {

    /// Which fields were written.
    private struct Bits {

        let bits: Int64
        var index: Int64 = 0

        /// Whether the next field was.
        mutating func next() -> Bool {
            defer { index += 1 }
            return bits & (1 << index) != 0
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        var bits = Bits(bits: try reader.readInt64())
        if bits.next() { isSealed = try reader.readInt32() == 1 }
        if bits.next() { sourceNodeId = try reader.readInt64() }
        if bits.next() { windowId = try reader.readInt32() }
        if bits.next() { parentNodeId = try reader.readInt64() }
        if bits.next() { labelForId = try reader.readInt64() }
        if bits.next() { labeledById = try reader.readInt64() }
        if release >= .android16, bits.next() { labeledByIds = try reader.readInt64Array() ?? [] }
        if bits.next() { traversalBefore = try reader.readInt64() }
        if bits.next() { traversalAfter = try reader.readInt64() }
        if release >= .android14, bits.next() { minimumMillisecondsBetweenContentChanges = try reader.readInt64() }
        if bits.next() { connectionId = try reader.readInt32() }
        if bits.next() { childNodeIds = try reader.readInt64Array() ?? [] }
        if bits.next() { boundsInParent = try Self.readRect(from: &reader) }
        if bits.next() { boundsInScreen = try Self.readRect(from: &reader) }
        if release >= .android14, bits.next() { boundsInWindow = try Self.readRect(from: &reader) }
        if bits.next() { actions = try Self.readActions(from: &reader) }
        if bits.next() { maxTextLength = try reader.readInt32() }
        if bits.next() { movementGranularities = try reader.readInt32() }
        if bits.next() { properties = Properties(rawValue: try reader.readInt32()) }
        if bits.next() { packageName = try reader.readCharSequence() }
        if bits.next() { className = try reader.readCharSequence() }
        if bits.next() { text = try reader.readCharSequence() }
        if bits.next() { hintText = try reader.readCharSequence() }
        if bits.next() { error = try reader.readCharSequence() }
        if bits.next() { stateDescription = try reader.readCharSequence() }
        if bits.next() { contentDescription = try reader.readCharSequence() }
        if release >= .android16, bits.next() { supplementalDescription = try reader.readCharSequence() }
        if bits.next() { paneTitle = try reader.readCharSequence() }
        if bits.next() { tooltipText = try reader.readCharSequence() }
        if release >= .android14, bits.next() { containerTitle = try reader.readCharSequence() }
        if bits.next() { viewIdResourceName = try reader.readString() }
        if release >= .android13, bits.next() { uniqueId = try reader.readString() }
        if bits.next() { textSelectionStart = try reader.readInt32() }
        if bits.next() { textSelectionEnd = try reader.readInt32() }
        if bits.next() { inputType = try reader.readInt32() }
        if bits.next() { liveRegion = try reader.readInt32() }
        if bits.next() { drawingOrderInParent = try reader.readInt32() }
        if bits.next() { extraDataKeys = try reader.readStringArray()?.compactMap { $0 } }
        if bits.next() { extras = try reader.readBundle() }
        if bits.next() { rangeInfo = try RangeInfo(from: &reader) }
        if bits.next() { collectionInfo = try CollectionInfo(from: &reader, release: release) }
        if bits.next() { collectionItemInfo = try CollectionItemInfo(from: &reader, release: release) }
        if bits.next() {
            touchDelegates = try reader.readArray {
                TouchDelegate(region: try Region(from: &$0), accessibilityId: try $0.readInt64())
            } ?? []
        }
        if bits.next() { extraRenderingInfo = try ExtraRenderingInfo(from: &reader) }
        if bits.next() { leashedChild = try reader.readStrongBinder() }
        if bits.next() { leashedParent = try reader.readStrongBinder() }
        if bits.next() { leashedParentNodeId = try reader.readInt64() }
        guard release >= .android16 else { return }
        if bits.next() {
            selection = Selection(
                start: .init(offset: try reader.readInt32(), sourceNodeId: try reader.readInt64()),
                end: .init(offset: try reader.readInt32(), sourceNodeId: try reader.readInt64())
            )
        }
        if bits.next() { checked = try reader.readInt32() }
        if bits.next() { expandedState = try reader.readInt32() }
    }

    private static func readRect(from reader: inout Parcel.Reader) throws -> Rect {
        let (top, bottom) = (try reader.readInt32(), try reader.readInt32())
        return Rect(left: try reader.readInt32(), top: top, right: try reader.readInt32(), bottom: bottom)
    }

    /// As in Java, bits that no action has are ignored, and an action replaces
    /// an earlier one with its ID.
    private static func readActions(from reader: inout Parcel.Reader) throws -> [Action] {
        let bits = try reader.readInt64()
        var actions = [Action]()
        for (bit, id) in Action.standardIds.enumerated() where bits & (1 << Int64(bit)) != 0 {
            actions.append(Action(id: id))
        }
        for action in try reader.readArray({ try Action(from: &$0) }) ?? [] {
            actions.removeAll { $0.id == action.id }
            actions.append(action)
        }
        return actions
    }
}

private extension AccessibilityNodeInfo.RangeInfo {

    init(from reader: inout Parcel.Reader) throws {
        self.init(
            type: try reader.readInt32(), minimum: try reader.readFloat(), maximum: try reader.readFloat(),
            current: try reader.readFloat()
        )
    }

    func write(to parcel: inout Parcel) {
        parcel.append(type)
        parcel.appendFloat(minimum)
        parcel.appendFloat(maximum)
        parcel.appendFloat(current)
    }
}

private extension AccessibilityNodeInfo.CollectionInfo {

    init(from reader: inout Parcel.Reader, release: AndroidRelease) throws {
        self.init(
            rowCount: try reader.readInt32(), columnCount: try reader.readInt32(),
            isHierarchical: try reader.readInt32() == 1, selectionMode: try reader.readInt32()
        )
        if release >= .android15 {
            itemCount = try reader.readInt32()
            importantForAccessibilityItemCount = try reader.readInt32()
        }
    }

    func write(to parcel: inout Parcel, release: AndroidRelease) {
        parcel.append(rowCount)
        parcel.append(columnCount)
        parcel.append(isHierarchical)
        parcel.append(selectionMode)
        if release >= .android15 {
            parcel.append(itemCount)
            parcel.append(importantForAccessibilityItemCount)
        }
    }
}

private extension AccessibilityNodeInfo.CollectionItemInfo {

    init(from reader: inout Parcel.Reader, release: AndroidRelease) throws {
        let rowTitle = release >= .android13 ? try reader.readString() : nil
        let (rowIndex, rowSpan) = (try reader.readInt32(), try reader.readInt32())
        let columnTitle = release >= .android13 ? try reader.readString() : nil
        self.init(
            rowIndex: rowIndex, rowSpan: rowSpan, columnIndex: try reader.readInt32(),
            columnSpan: try reader.readInt32()
        )
        self.rowTitle = rowTitle
        self.columnTitle = columnTitle
        isHeading = try reader.readInt32() == 1
        isSelected = try reader.readInt32() == 1
    }

    func write(to parcel: inout Parcel, release: AndroidRelease) {
        if release >= .android13 { Self.write(rowTitle, to: &parcel) }
        parcel.append(rowIndex)
        parcel.append(rowSpan)
        if release >= .android13 { Self.write(columnTitle, to: &parcel) }
        parcel.append(columnIndex)
        parcel.append(columnSpan)
        parcel.append(isHeading)
        parcel.append(isSelected)
    }

    static func write(_ title: String?, to parcel: inout Parcel) {
        if let title { parcel.append(title) } else { parcel.appendNullString() }
    }
}

private extension AccessibilityNodeInfo.ExtraRenderingInfo {

    init(from reader: inout Parcel.Reader) throws {
        self.init()
        switch try Bundle.Value(from: &reader) {
        case .null: break
        case let .size(width, height): layoutSize = LayoutSize(width: width, height: height)
        case let value: throw ParcelableClassError(expected: "android.util.Size", actual: "\(value)")
        }
        textSizeInPixels = try reader.readFloat()
        textSizeUnit = try reader.readInt32()
    }

    func write(to parcel: inout Parcel) throws {
        let size = layoutSize.map { Bundle.Value.size(width: $0.width, height: $0.height) } ?? .null
        try size.write(to: &parcel)
        parcel.appendFloat(textSizeInPixels)
        parcel.append(textSizeUnit)
    }
}
