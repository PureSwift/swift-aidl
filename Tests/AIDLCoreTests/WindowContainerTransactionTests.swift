@testable import AndroidFramework
import Binder
import Testing

/// `WindowContainerTransaction` and the types inside it, as their Java
/// `writeToParcel` writes them.
@Suite struct WindowContainerTransactionTests {

    private let token = BinderStub(descriptor: "android.window.IWindowContainerToken")
    private let other = BinderStub(descriptor: "other")
    private let activity = BinderStub(descriptor: "activity")
    private let fragment = BinderStub(descriptor: "fragment")
    private let organizer = BinderStub(descriptor: "android.window.ITaskFragmentOrganizer")

    private func rect(_ parcel: inout Parcel, _ left: Int32, _ top: Int32, _ right: Int32, _ bottom: Int32) {
        parcel.append(left); parcel.append(top); parcel.append(right); parcel.append(bottom)
    }

    // MARK: - Values

    /// The relative bounds bit: `1 << 9` on Android 14 and 15, `1 << 8` since.
    private func changeMask(_ release: AndroidRelease) -> Int32 {
        var mask: Int32 = 1 | 1 << 2  // focusable, PiP callback
        if release < .android16 { mask |= 1 << 4 }
        if release >= .android14 { mask |= release >= .android16 ? 1 << 8 : 1 << 9 }
        return mask
    }

    private func change(_ release: AndroidRelease) -> WindowContainerTransaction.Change {
        var change = WindowContainerTransaction.Change()
        change.isFocusable = false
        change.changeMask = changeMask(release)
        change.configSetMask = 4
        change.windowSetMask = 1
        change.pinnedBounds = Rect(left: 1, top: 2, right: 3, bottom: 4)
        if release < .android16 { change.boundsChangeSurfaceBounds = Rect(right: 10, bottom: 10) }
        if release >= .android12 { change.ignoresOrientationRequest = true }
        if release >= .android14 {
            change.isDragResizing = true
            change.relativeBounds = Rect(left: 5, top: 5, right: 6, bottom: 6)
        }
        if release >= .android15 { change.isConfigAtTransitionEnd = true }
        change.windowingMode = 1
        change.activityWindowingMode = 5
        return change
    }

    private func creationParams(_ release: AndroidRelease) -> TaskFragmentCreationParams {
        var params = TaskFragmentCreationParams(
            organizer: TaskFragmentOrganizerToken(organizer: organizer),
            fragmentToken: BinderToken(fragment), ownerToken: BinderToken(activity)
        )
        params.initialBounds = Rect(right: 50, bottom: 50)
        params.windowingMode = 6
        if release >= .android14 { params.pairedActivityToken = BinderToken(activity) }
        if release >= .android15 {
            params.allowsTransitionWhenEmpty = true
            params.overrideOrientation = 1
        }
        if release >= .android16 { params.configurationChangeMask = 0x80 }
        return params
    }

    private func op(_ release: AndroidRelease) -> WindowContainerTransaction.HierarchyOp {
        var op = WindowContainerTransaction.HierarchyOp(
            type: release >= .android12 ? 2 : 0,
            container: WindowContainerToken(binder: token), reparent: WindowContainerToken(binder: other), toTop: true
        )
        if release >= .android12 {
            op.windowingModes = [1, 5]
            op.launchOptions = Bundle(["k": .int(1)])
        }
        if release == .android13 {
            op.insetsTypes = [8]
            op.insetsProviderFrame = Rect(right: 1, bottom: 1)
        }
        if release == .android12L || release == .android13 {
            op.movesAdjacentTogether = true
            op.taskFragmentCreationParams = creationParams(release)
        }
        if release >= .android12L { op.reparentsTopOnly = true }
        if release >= .android14 {
            var provider = InsetsFrameProvider(id: 3, source: 1, insetsSize: Insets(top: 24))
            provider.insetsSizeOverrides = [.init(windowType: 2011, insetsSize: nil)]
            if release >= .android15 { provider.boundingRects = [Rect(right: 5, bottom: 5)] }
            op.insetsFrameProvider = provider
            var operation = TaskFragmentOperation(type: 0)
            operation.creationParams = creationParams(release)
            operation.activityToken = BinderToken(activity)
            operation.animationParams = TaskFragmentAnimationParams(animationBackgroundColor: Int32(bitPattern: 0xFF00_0000))
            if release >= .android15 { operation.booleanValue = true }
            op.taskFragmentOperation = operation
            op.isAlwaysOnTop = true
        }
        if release >= .android15 {
            op.bounds = Rect(right: 100, bottom: 100)
            op.includesParents = true
            op.insetsFrameOwner = BinderToken(activity)
        }
        if release >= .android16 {
            op.containers = [WindowContainerToken(binder: token)]
            op.keyguardState = KeyguardState(isKeyguardShowing: true, isAodShowing: false)
            op.isTrimmableFromRecents = false
            op.excludeInsetsTypes = 2
        }
        return op
    }

    // MARK: - Expected bytes

    private func appendChange(_ release: AndroidRelease, to p: inout Parcel) throws {
        try Configuration().write(to: &p)
        p.append(false); p.append(false)  // focusable, hidden
        if release >= .android12 { p.append(true) }
        if release >= .android14 { p.append(false); p.append(true) }  // translucent, drag resizing
        p.append(changeMask(release)); p.append(Int32(4)); p.append(Int32(1))
        rect(&p, 1, 2, 3, 4)
        if release < .android16 { rect(&p, 0, 0, 10, 10) }
        if release >= .android14 { rect(&p, 5, 5, 6, 6) }
        if release >= .android15 { p.append(true) }
        p.append(Int32(1)); p.append(Int32(5))
    }

    private func appendCreationParams(_ release: AndroidRelease, to p: inout Parcel) {
        p.appendStrongBinder(organizer); p.appendStrongBinder(fragment); p.appendStrongBinder(activity)
        rect(&p, 0, 0, 50, 50)
        p.append(Int32(6))
        if release >= .android14 { p.appendStrongBinder(nil); p.appendStrongBinder(activity) }
        if release >= .android15 { p.append(true); p.append(Int32(1)) }
        if release >= .android16 { p.append(Int32(0x80)) }
    }

    private func appendOp(_ release: AndroidRelease, to p: inout Parcel) throws {
        if release >= .android12 { p.append(Int32(2)) }
        p.appendStrongBinder(token)
        if release >= .android16 { p.append(Int32(1)); p.appendStrongBinder(token) }
        if release >= .android15 { p.append(Int32(1)); rect(&p, 0, 0, 100, 100); p.append(true) }
        p.appendStrongBinder(other)
        if release == .android13 {
            p.append(Int32(1)); p.append(Int32(8))
            p.append(Int32(1)); rect(&p, 0, 0, 1, 1)
        }
        if release >= .android14 {
            p.append(Int32(1))  // InsetsFrameProvider present
            p.append(Int32(3)); p.append(Int32(1)); p.append(Int32(0))
            p.append(Int32(1)); rect(&p, 0, 24, 0, 0)  // Insets
            p.append(Int32(1)); p.append(Int32(1)); p.append(Int32(2011)); p.append(Int32(0))  // one override
            p.append(Int32(0)); p.append(Int32(0))  // arbitrary rectangle, minimal insets
            if release >= .android15 { p.append(Int32(1)); p.append(Int32(1)); rect(&p, 0, 0, 5, 5) }
        }
        if release >= .android15 { p.appendStrongBinder(activity) }
        p.append(true)  // to top
        if release >= .android12L { p.append(true) }  // reparent top only
        if release == .android12L || release == .android13 { p.append(true) }  // move adjacent together
        guard release >= .android12 else { return }
        p.append(Int32(2)); p.append(Int32(1)); p.append(Int32(5))
        p.append(Int32(-1))
        try p.appendBundle(Bundle(["k": .int(1)]))
        if release >= .android16 { p.append(Int32(-1)) }
        guard release >= .android12L else { return }
        p.append(Int32(0))  // activity intent
        if release == .android12L || release == .android13 { p.append(Int32(1)); appendCreationParams(release, to: &p) }
        if release >= .android14 {
            p.append(Int32(1)); p.append(Int32(0))
            p.append(Int32(1)); appendCreationParams(release, to: &p)
            p.appendStrongBinder(activity)
            p.append(Int32(0)); p.append(Int32(-1))  // intent, bundle
            p.appendStrongBinder(nil)
            p.append(Int32(1)); p.append(Int32(bitPattern: 0xFF00_0000))
            if release >= .android15 { p.append(Int32(0)); p.append(Int32(0)); p.append(Int32(0)) }
            if release >= .android15 { p.append(true); p.append(Int32(0)) }  // boolean, no surface transaction
        }
        if release >= .android16 { p.append(Int32(1)); p.append(true); p.append(false) }
        p.append(Int32(0))  // pending intent
        if release >= .android13 { p.append(Int32(0)) }  // shortcut
        guard release >= .android14 else { return }
        p.append(true); p.append(false)
        guard release >= .android16 else { return }
        p.append(false); p.append(Int32(2)); p.append(false); p.append(Int32(0))
    }

    @Test(arguments: AndroidRelease.allCases)
    func matchesJava(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var transaction = WindowContainerTransaction(
                changes: [.init(container: WindowContainerToken(binder: token), change: change(release))],
                hierarchyOps: [op(release)]
            )
            if release >= .android12L { transaction.errorCallbackToken = BinderToken(other) }

            var e = Parcel()
            e.append(Int32(1))
            e.append(Int32(15)); e.appendStrongBinder(token)
            e.append(Int32(4))
            var value = Parcel()
            value.append("android.window.WindowContainerTransaction$Change")
            try appendChange(release, to: &value)
            if release >= .android13 { e.append(Int32(value.bytes.count)) }
            e.appendRaw(value.bytes)
            e.append(Int32(1))
            if release >= .android13 {
                e.append(Int32(1))
            } else {
                e.append(Int32(4)); e.append("android.window.WindowContainerTransaction$HierarchyOp")
            }
            try appendOp(release, to: &e)
            if release >= .android12L { e.appendStrongBinder(other); e.appendStrongBinder(nil) }

            var parcel = Parcel()
            try transaction.write(to: &parcel)
            #expect(parcel.bytes == e.bytes)
            var reader = parcel.reader()
            #expect(try WindowContainerTransaction(from: &reader) == transaction)
            #expect(reader.isAtEnd)
        }
    }

    // MARK: - Unsupported contents

    @Test func writingSetsTheRectangleBitsAndDropsTheTransactionBit() throws {
        var change = WindowContainerTransaction.Change()
        change.changeMask = 1 << 1
        change.pinnedBounds = Rect(right: 1, bottom: 1)
        try AndroidRelease.$scoped.withValue(.android16) {
            var parcel = Parcel()
            try change.write(to: &parcel)
            var reader = parcel.reader()
            let read = try WindowContainerTransaction.Change(from: &reader)
            #expect(read.changeMask == 1 << 2)
            #expect(read.pinnedBounds == Rect(right: 1, bottom: 1))
        }
    }

    @Test func readingASurfaceTransactionThrows() throws {
        try AndroidRelease.$scoped.withValue(.android16) {
            var parcel = Parcel()
            try Configuration().write(to: &parcel)
            for _ in 0 ..< 5 { parcel.append(false) }
            parcel.append(Int32(1 << 1)); parcel.append(Int32(0)); parcel.append(Int32(0))
            var reader = parcel.reader()
            #expect(throws: WindowContainerTransactionError.surfaceTransaction) {
                try WindowContainerTransaction.Change(from: &reader)
            }
        }
    }

    @Test(arguments: AndroidRelease.allCases.filter { $0 >= .android13 })
    func hierarchyOpCarriesAShortcut(release: AndroidRelease) throws {
        try AndroidRelease.$scoped.withValue(release) {
            var op = WindowContainerTransaction.HierarchyOp(type: 7)
            var shortcut = ShortcutInfo(userId: 0, id: "compose", packageName: "com.example")
            shortcut.flags = ShortcutInfo.keyFieldsOnlyFlag
            op.shortcutInfo = shortcut
            var parcel = Parcel()
            try op.write(to: &parcel)
            var reader = parcel.reader()
            #expect(try WindowContainerTransaction.HierarchyOp(from: &reader) == op)
            #expect(reader.isAtEnd)
        }
    }

    @Test func taskFragmentOperationRejectsASurfaceTransaction() throws {
        try AndroidRelease.$scoped.withValue(.android15) {
            var parcel = Parcel()
            parcel.append(Int32(0)); parcel.append(Int32(0)); parcel.appendStrongBinder(nil)
            parcel.append(Int32(0)); parcel.append(Int32(-1)); parcel.appendStrongBinder(nil); parcel.append(Int32(0))
            parcel.append(false); parcel.append(Int32(1))
            var reader = parcel.reader()
            #expect(throws: WindowContainerTransactionError.surfaceTransaction) { try TaskFragmentOperation(from: &reader) }
        }
    }
}
