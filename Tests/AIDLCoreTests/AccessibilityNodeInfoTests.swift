@testable import AndroidFramework
import Binder
import Testing

/// `AccessibilityNodeInfo` and `PointF`, against field lists taken from each
/// release's Java `writeToParcel`.
@Suite struct AccessibilityNodeInfoTests {

    private typealias Action = AccessibilityNodeInfo.Action

    private static let child = BinderStub(descriptor: "child")
    private static let parent = BinderStub(descriptor: "parent")

    private static func on(_ release: AndroidRelease, _ body: () throws -> Void) throws {
        try AndroidRelease.$scoped.withValue(release) { () throws in try body() }
    }

    private static func parcel(_ write: (inout Parcel) throws -> Void) rethrows -> Parcel {
        var parcel = Parcel()
        try write(&parcel)
        return parcel
    }

    private static func ints(_ values: Int32..., to parcel: inout Parcel) {
        for value in values { parcel.append(value) }
    }

    private static func text(_ string: String, to parcel: inout Parcel) {
        parcel.append(Int32(1))
        parcel.appendString8(string)
    }

    /// A node with every field set, each to a value of its own.
    private static func everything() -> AccessibilityNodeInfo {
        var node = AccessibilityNodeInfo()
        node.isSealed = true; node.sourceNodeId = 1; node.windowId = 2; node.parentNodeId = 3
        node.labelForId = 4; node.labeledById = 5; node.labeledByIds = [6, 5]
        node.traversalBefore = 7; node.traversalAfter = 8
        node.minimumMillisecondsBetweenContentChanges = 9; node.connectionId = 10; node.childNodeIds = [11, 12]
        node.boundsInParent = Rect(left: 1, top: 2, right: 3, bottom: 4)
        node.boundsInScreen = Rect(left: 5, top: 6, right: 7, bottom: 8)
        node.boundsInWindow = Rect(left: 9, top: 10, right: 11, bottom: 12)
        node.actions = [.focus, .setText, Action(id: 99, label: "Archive")]
        node.maxTextLength = 13; node.movementGranularities = 14; node.properties = [.checkable, .enabled]
        node.packageName = "package"; node.className = "class"; node.text = "text"; node.hintText = "hint"
        node.error = "error"; node.stateDescription = "state"; node.contentDescription = "content"
        node.supplementalDescription = "supplemental"; node.paneTitle = "pane"; node.tooltipText = "tooltip"
        node.containerTitle = "container"; node.viewIdResourceName = "p:id/v"; node.uniqueId = "unique"
        node.textSelectionStart = 15; node.textSelectionEnd = 16; node.inputType = 17; node.liveRegion = 18
        node.drawingOrderInParent = 19; node.extraDataKeys = ["key"]; node.extras = Bundle(["k": .int(1)])
        node.rangeInfo = .init(type: 1, minimum: 0, maximum: 2, current: 1)
        var collection = AccessibilityNodeInfo.CollectionInfo(rowCount: 20, columnCount: 21, isHierarchical: true, selectionMode: 2)
        collection.itemCount = 22; collection.importantForAccessibilityItemCount = 23
        node.collectionInfo = collection
        var item = AccessibilityNodeInfo.CollectionItemInfo(rowIndex: 24, rowSpan: 25, columnIndex: 26, columnSpan: 27)
        item.isSelected = true; item.rowTitle = "row"
        node.collectionItemInfo = item
        node.touchDelegates = [.init(region: Region(Rect(left: 0, top: 0, right: 1, bottom: 1)), accessibilityId: 28)]
        var rendering = AccessibilityNodeInfo.ExtraRenderingInfo(layoutSize: .init(width: 29, height: 30))
        rendering.textSizeInPixels = 31; rendering.textSizeUnit = 2
        node.extraRenderingInfo = rendering
        node.leashedChild = child; node.leashedParent = parent; node.leashedParentNodeId = 32
        node.selection = .init(start: .init(offset: 33, sourceNodeId: 34), end: .init(offset: 35, sourceNodeId: 36))
        node.checked = 2; node.expandedState = 3
        return node
    }

    /// What Java writes for ``everything()``.
    private static func appendEverything(to p: inout Parcel, _ release: AndroidRelease) throws {
        let fieldCounts: [AndroidRelease: Int64] = [
            .android11: 41, .android12: 41, .android12L: 41, .android13: 42, .android14: 45, .android15: 45, .android16: 50,
        ]
        p.append((Int64(1) << (try #require(fieldCounts[release]))) - 1)
        p.append(Int32(1)); p.append(Int64(1)); p.append(Int32(2))
        for id: Int64 in [3, 4, 5] { p.append(id) }
        if release >= .android16 { p.append(Int32(2)); p.append(Int64(6)); p.append(Int64(5)) }
        p.append(Int64(7)); p.append(Int64(8))
        if release >= .android14 { p.append(Int64(9)) }
        ints(10, 2, to: &p); p.append(Int64(11)); p.append(Int64(12))
        // Top, bottom, left, right.
        ints(2, 4, 1, 3, to: &p)
        ints(6, 8, 5, 7, to: &p)
        if release >= .android14 { ints(10, 12, 9, 11, to: &p) }
        p.append(Int64(1 | 1 << 21)); ints(1, 99, to: &p); text("Archive", to: &p)
        ints(13, 14, 0x81, to: &p)
        for string in ["package", "class", "text", "hint", "error", "state", "content"] { text(string, to: &p) }
        if release >= .android16 { text("supplemental", to: &p) }
        text("pane", to: &p); text("tooltip", to: &p)
        if release >= .android14 { text("container", to: &p) }
        p.append("p:id/v")
        if release >= .android13 { p.append("unique") }
        ints(15, 16, 17, 18, 19, 1, to: &p); p.append("key")
        try Bundle(["k": .int(1)]).write(to: &p)
        p.append(Int32(1)); for value: Float in [0, 2, 1] { p.appendFloat(value) }
        ints(20, 21, 1, 2, to: &p)
        if release >= .android15 { ints(22, 23, to: &p) }
        if release >= .android13 { p.append("row") }
        ints(24, 25, to: &p)
        if release >= .android13 { p.appendNullString() }
        ints(26, 27, 0, 1, to: &p)
        ints(1, 4, 0, 0, 1, 1, to: &p); p.append(Int64(28))
        ints(26, 29, 30, to: &p); p.appendFloat(31); p.append(Int32(2))
        p.appendStrongBinder(child); p.appendStrongBinder(parent); p.append(Int64(32))
        if release >= .android16 {
            p.append(Int32(33)); p.append(Int64(34)); p.append(Int32(35)); p.append(Int64(36)); ints(2, 3, to: &p)
        }
    }

    @Test(arguments: AndroidRelease.allCases) func everyField(release: AndroidRelease) throws {
        try Self.on(release) { () throws in
            let expected = try Self.parcel { try Self.appendEverything(to: &$0, release) }
            let written = try Self.parcel { try Self.everything().write(to: &$0) }
            #expect(written == expected)
            var reader = expected.reader()
            let read = try AccessibilityNodeInfo(from: &reader)
            #expect(reader.isAtEnd)
            #expect(try Self.parcel { try read.write(to: &$0) } == expected)
            if release == .android16 { #expect(read == Self.everything()) }
            if release < .android13 { #expect(read.uniqueId == nil) }
        }
    }

    /// One bit field and nothing else, since every default is left out.
    @Test(arguments: AndroidRelease.allCases) func defaults(release: AndroidRelease) throws {
        try Self.on(release) { () throws in
            let expected = Self.parcel { $0.append(Int64(0)) }
            #expect(try Self.parcel { try AccessibilityNodeInfo().write(to: &$0) } == expected)
            var reader = expected.reader()
            #expect(try AccessibilityNodeInfo(from: &reader) == AccessibilityNodeInfo())
        }
    }

    /// A field's bit moves when a release adds one before it.
    @Test func textBit() throws {
        var node = AccessibilityNodeInfo()
        node.text = "t"
        let bits: [(AndroidRelease, Int64)] = [(.android11, 18), (.android13, 18), (.android14, 20), (.android16, 21)]
        for (release, bit) in bits {
            try Self.on(release) { () throws in
                let expected = Self.parcel { $0.append(Int64(1) << bit); Self.text("t", to: &$0) }
                #expect(try Self.parcel { try node.write(to: &$0) } == expected, "\(release)")
            }
        }
    }

    // MARK: - Actions

    /// The bit of each action on the releases that changed them.
    @Test func actionBits() throws {
        let bits: [(AndroidRelease, [Action: Int])] = [
            (.android12, [.showOnScreen: 22, .scrollToPosition: 23, .scrollUp: 24, .pageUp: 28, .contextClick: 32, .imeEnter: 38]),
            (.android12L, [.scrollUp: 24, .imeEnter: 38, .dragStart: 39, .dragCancel: 41]),
            (.android13, [.scrollUp: 24, .dragCancel: 41, .showTextSuggestions: 42]),
            (.android14, [.scrollToPosition: 23, .scrollInDirection: 24, .scrollUp: 25, .imeEnter: 39, .showTextSuggestions: 43]),
            (.android16, [.scrollInDirection: 24, .showTextSuggestions: 43, .setExtendedSelection: 44]),
        ]
        for (release, actions) in bits {
            try Self.on(release) { () throws in
                for (action, bit) in actions {
                    var node = AccessibilityNodeInfo()
                    node.actions = [action]
                    let parcel = try Self.parcel { try node.write(to: &$0) }
                    var reader = parcel.reader()
                    _ = try reader.readInt64()
                    #expect(try reader.readInt64() == 1 << Int64(bit), "\(action) on \(release)")
                    #expect(try reader.readInt32() == 0)
                    var again = parcel.reader()
                    #expect(try AccessibilityNodeInfo(from: &again).actions == [action])
                }
            }
        }
    }

    /// One with a label, or that the release does not have, is written whole.
    @Test func actionsWrittenWhole() throws {
        var node = AccessibilityNodeInfo()
        node.actions = [.click, Action(id: Action.click.id, label: "Open"), .scrollInDirection]
        try Self.on(.android13) { () throws in
            let parcel = try Self.parcel { try node.write(to: &$0) }
            let expected = try Self.parcel {
                $0.append(Int64(1) << 12); $0.append(Int64(1) << 4)
                Self.ints(2, 16, to: &$0); Self.text("Open", to: &$0)
                $0.append(Int32(0x0102_005E)); try $0.appendCharSequence(nil)
            }
            #expect(parcel == expected)
            // The later one with an ID replaces the earlier.
            var reader = parcel.reader()
            #expect(try AccessibilityNodeInfo(from: &reader).actions == Array(node.actions.dropFirst()))
        }
    }

    @Test func truncated() throws {
        var parcel = Parcel()
        parcel.append(Int64(1) << 9); parcel.append(Int32.max)  // children
        var reader = parcel.reader()
        #expect(throws: ParcelError.self) { try AccessibilityNodeInfo(from: &reader) }
    }

    @Test func nodeIds() {
        #expect(AccessibilityNodeInfo.undefinedNodeId == 0x7FFF_FFFF_7FFF_FFFF)
        #expect(AccessibilityNodeInfo.rootNodeId == Int64(bitPattern: 0xFFFF_FFFF_7FFF_FFFE))
    }

    // MARK: - PointF

    @Test func pointF() throws {
        let expected = Self.parcel { $0.appendFloat(0.5); $0.appendFloat(-2) }
        let point = PointF(x: 0.5, y: -2)
        #expect(try Self.parcel { try point.write(to: &$0) } == expected)
        var reader = expected.reader()
        #expect(try PointF(from: &reader) == point)
    }
}
