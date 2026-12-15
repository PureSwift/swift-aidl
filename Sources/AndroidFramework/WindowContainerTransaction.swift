import Binder

/// `android.window.WindowContainerTransaction`: a batch of changes to window
/// containers, applied together by the window organizer.
///
/// Matches `WindowContainerTransaction.writeToParcel` for
/// ``AndroidRelease/current``: the changes as a `writeMap` from each
/// container's binder to its ``Change``, then the hierarchy operations, in
/// order. They are written with `writeList` through Android 12L, and as a typed
/// list since 13. Android 12L added the error callback token and the task
/// fragment organizer after them.
///
/// `writeValue` writes each change, and through 12L each operation, as a
/// `VAL_PARCELABLE` with its Java class name; since Android 13 a change's is
/// length-prefixed.
///
/// A change's bounds-change `SurfaceControl.Transaction` is not supported. It
/// is native data that cannot be represented, so it is never written, and
/// reading one throws ``WindowContainerTransactionError/surfaceTransaction``.
public struct WindowContainerTransaction: BinderParcelable, Equatable, Sendable {

    /// A container and the change to it.
    public struct Entry: Equatable, Sendable {
        public var container: WindowContainerToken
        public var change: Change

        public init(container: WindowContainerToken, change: Change) {
            self.container = container
            self.change = change
        }
    }

    /// `WindowContainerTransaction.Change`: changes to one container.
    ///
    /// | Android | Changes |
    /// |---|---|
    /// | 11 | configuration (in place), focusable, hidden, the change, configuration and window masks, the optional rectangles, windowing modes |
    /// | 12 | adds ignoring orientation requests |
    /// | 14 | adds force translucent, drag resizing and relative bounds |
    /// | 15 | adds applying the configuration at the end of the transition |
    /// | 16 | drops the bounds-change surface rectangle, renumbering the later mask bits |
    ///
    /// The rectangles are sent only when their bit is in the change mask.
    /// Writing sets or clears those bits to match which rectangles are
    /// present, and clears the surface transaction bit.
    public struct Change: Equatable, Sendable {
        public var configuration = Configuration()
        public var isFocusable: Bool = true
        public var isHidden: Bool = false

        /// Android 12 added it.
        public var ignoresOrientationRequest: Bool = false

        /// Android 14 added it, as it did the next.
        public var isForceTranslucent: Bool = false
        public var isDragResizing: Bool = false

        /// `CHANGE_*` bits, which differ between releases.
        public var changeMask: Int32 = 0

        /// `ActivityInfo.CONFIG_*` bits.
        public var configSetMask: Int32 = 0

        /// `WindowConfiguration.WINDOW_CONFIG_*` bits.
        public var windowSetMask: Int32 = 0

        /// Bounds for the picture-in-picture callback.
        public var pinnedBounds: Rect?

        /// The surface bounds of a bounds change. Android 11 to 15 only.
        public var boundsChangeSurfaceBounds: Rect?

        /// Android 14 added it.
        public var relativeBounds: Rect?

        /// Android 15 added it.
        public var isConfigAtTransitionEnd: Bool = false

        /// `WindowConfiguration.WINDOWING_MODE_*`, as is the next.
        public var windowingMode: Int32 = -1
        public var activityWindowingMode: Int32 = -1

        public init() {}

        /// `CHANGE_BOUNDS_TRANSACTION`.
        static let boundsTransactionBit: Int32 = 1 << 1

        /// `CHANGE_PIP_CALLBACK`.
        static let pinnedBoundsBit: Int32 = 1 << 2

        /// `CHANGE_BOUNDS_TRANSACTION_RECT`, before Android 16.
        static let surfaceBoundsBit: Int32 = 1 << 4

        /// `CHANGE_RELATIVE_BOUNDS`, which Android 16 renumbered.
        static var relativeBoundsBit: Int32 {
            AndroidRelease.current >= .android16 ? 1 << 8 : 1 << 9
        }

        init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            configuration = try Configuration(from: &reader)
            isFocusable = try reader.readBool()
            isHidden = try reader.readBool()
            if release >= .android12 { ignoresOrientationRequest = try reader.readBool() }
            if release >= .android14 {
                isForceTranslucent = try reader.readBool()
                isDragResizing = try reader.readBool()
            }
            changeMask = try reader.readInt32()
            configSetMask = try reader.readInt32()
            windowSetMask = try reader.readInt32()
            if changeMask & Self.pinnedBoundsBit != 0 { pinnedBounds = try Rect(from: &reader) }
            if changeMask & Self.boundsTransactionBit != 0 { throw WindowContainerTransactionError.surfaceTransaction }
            if release < .android16, changeMask & Self.surfaceBoundsBit != 0 {
                boundsChangeSurfaceBounds = try Rect(from: &reader)
            }
            if release >= .android14, changeMask & Self.relativeBoundsBit != 0 {
                relativeBounds = try Rect(from: &reader)
            }
            if release >= .android15 { isConfigAtTransitionEnd = try reader.readBool() }
            windowingMode = try reader.readInt32()
            activityWindowingMode = try reader.readInt32()
        }

        func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            func flag(_ mask: inout Int32, _ bit: Int32, _ isSet: Bool) {
                mask = isSet ? mask | bit : mask & ~bit
            }
            var mask = changeMask
            flag(&mask, Self.boundsTransactionBit, false)
            flag(&mask, Self.pinnedBoundsBit, pinnedBounds != nil)
            if release < .android16 { flag(&mask, Self.surfaceBoundsBit, boundsChangeSurfaceBounds != nil) }
            if release >= .android14 { flag(&mask, Self.relativeBoundsBit, relativeBounds != nil) }

            try configuration.write(to: &parcel)
            parcel.append(isFocusable)
            parcel.append(isHidden)
            if release >= .android12 { parcel.append(ignoresOrientationRequest) }
            if release >= .android14 {
                parcel.append(isForceTranslucent)
                parcel.append(isDragResizing)
            }
            parcel.append(mask)
            parcel.append(configSetMask)
            parcel.append(windowSetMask)
            if let pinnedBounds { try pinnedBounds.write(to: &parcel) }
            if release < .android16, let boundsChangeSurfaceBounds { try boundsChangeSurfaceBounds.write(to: &parcel) }
            if release >= .android14, let relativeBounds { try relativeBounds.write(to: &parcel) }
            if release >= .android15 { parcel.append(isConfigAtTransitionEnd) }
            parcel.append(windowingMode)
            parcel.append(activityWindowingMode)
        }
    }

    /// `WindowContainerTransaction.HierarchyOp`: one hierarchy operation,
    /// such as a reparent or a reorder.
    ///
    /// | Android | Changes |
    /// |---|---|
    /// | 11 | container, reparent target, to top |
    /// | 12 | adds the operation type (first), windowing modes, activity types and launch options |
    /// | 12L | adds reparenting the top only, moving adjacent together, and typed activity intent, task fragment creation parameters and pending intent |
    /// | 13 | adds insets types and frame, and the shortcut |
    /// | 14 | the insets become an ``InsetsFrameProvider``; drops moving adjacent together; the creation parameters become a ``TaskFragmentOperation``; adds always on top and reparenting the leaf task if relaunched |
    /// | 15 | adds bounds, including parents and the insets frame owner |
    /// | 16 | adds several containers, app compat options, keyguard state, trimmable from recents, excluded insets types, disabling launch adjacent and safe region bounds |
    public struct HierarchyOp: BinderParcelable, Equatable, Sendable {

        /// `HIERARCHY_OP_TYPE_*`. Not sent on Android 11, where every
        /// operation is a reparent or reorder.
        public var type: Int32
        public var container: WindowContainerToken?

        /// Android 16 added it.
        public var containers: [WindowContainerToken]?

        /// Android 15 added it, as it did the next.
        public var bounds: Rect?
        public var includesParents: Bool = false
        public var reparent: WindowContainerToken?

        /// `WindowInsets.Type` values. Android 13 only, as is the next.
        public var insetsTypes: [Int32]?
        public var insetsProviderFrame: Rect?

        /// Android 14 added it.
        public var insetsFrameProvider: InsetsFrameProvider?

        /// Android 15 added it.
        public var insetsFrameOwner: BinderToken?
        public var toTop: Bool = false

        /// Android 12L added it.
        public var reparentsTopOnly: Bool = false

        /// Android 12L and 13 only.
        public var movesAdjacentTogether: Bool = false

        /// Android 12 added it, as it did the next two.
        public var windowingModes: [Int32]?
        public var activityTypes: [Int32]?
        public var launchOptions: Bundle?

        /// Android 16 added it.
        public var appCompatOptions: Bundle?

        /// Android 12L added it.
        public var activityIntent: Intent?

        /// Android 12L and 13 only; Android 14 replaced it with
        /// ``taskFragmentOperation``.
        public var taskFragmentCreationParams: TaskFragmentCreationParams?

        /// Android 14 added it.
        public var taskFragmentOperation: TaskFragmentOperation?

        /// Android 16 added it.
        public var keyguardState: KeyguardState?

        /// Android 12L added it.
        public var pendingIntent: PendingIntent?

        /// Android 13 added it.
        public var shortcutInfo: ShortcutInfo?

        /// Android 14 added it, as it did the next.
        public var isAlwaysOnTop: Bool = false
        public var reparentsLeafTaskIfRelaunch: Bool = false

        /// Android 16 added it, as it did the fields that follow.
        public var isTrimmableFromRecents: Bool = true

        /// `WindowInsets.Type` bits.
        public var excludeInsetsTypes: Int32 = 0
        public var isLaunchAdjacentDisabled: Bool = false
        public var safeRegionBounds: Rect?

        public init(type: Int32, container: WindowContainerToken? = nil, reparent: WindowContainerToken? = nil, toTop: Bool = false) {
            self.type = type
            self.container = container
            self.reparent = reparent
            self.toTop = toTop
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            self.init(type: release >= .android12 ? try reader.readInt32() : 0)
            container = try reader.readContainer()
            if release >= .android16 {
                containers = try reader.readArray { try $0.readContainer() }?.compactMap { $0 }
            }
            if release >= .android15 {
                bounds = try reader.readPresent(Rect.self)
                includesParents = try reader.readBool()
            }
            reparent = try reader.readContainer()
            if release == .android13 {
                insetsTypes = try reader.readInt32Array()
                if try reader.readInt32() != 0 { insetsProviderFrame = try Rect(from: &reader) }
            }
            if release >= .android14 { insetsFrameProvider = try reader.readPresent(InsetsFrameProvider.self) }
            if release >= .android15 { insetsFrameOwner = try reader.readToken() }
            toTop = try reader.readBool()
            if release >= .android12L { reparentsTopOnly = try reader.readBool() }
            if release >= .android12L, release < .android14 { movesAdjacentTogether = try reader.readBool() }
            guard release >= .android12 else { return }
            windowingModes = try reader.readInt32Array()
            activityTypes = try reader.readInt32Array()
            launchOptions = try reader.readBundle()
            if release >= .android16 { appCompatOptions = try reader.readBundle() }
            guard release >= .android12L else { return }
            activityIntent = try reader.readPresent(Intent.self)
            if release >= .android14 {
                taskFragmentOperation = try reader.readPresent(TaskFragmentOperation.self)
            } else {
                taskFragmentCreationParams = try reader.readPresent(TaskFragmentCreationParams.self)
            }
            if release >= .android16 { keyguardState = try reader.readPresent(KeyguardState.self) }
            pendingIntent = try reader.readPresent(PendingIntent.self)
            guard release >= .android13 else { return }
            shortcutInfo = try reader.readPresent(ShortcutInfo.self)
            guard release >= .android14 else { return }
            isAlwaysOnTop = try reader.readBool()
            reparentsLeafTaskIfRelaunch = try reader.readBool()
            guard release >= .android16 else { return }
            isTrimmableFromRecents = try reader.readBool()
            excludeInsetsTypes = try reader.readInt32()
            isLaunchAdjacentDisabled = try reader.readBool()
            safeRegionBounds = try reader.readPresent(Rect.self)
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            if release >= .android12 { parcel.append(type) }
            parcel.appendStrongBinder(container?.binder)
            if release >= .android16 {
                if let containers {
                    parcel.append(Int32(containers.count))
                    for container in containers { parcel.appendStrongBinder(container.binder) }
                } else {
                    parcel.append(Int32(-1))
                }
            }
            if release >= .android15 {
                try parcel.appendPresent(bounds)
                parcel.append(includesParents)
            }
            parcel.appendStrongBinder(reparent?.binder)
            if release == .android13 {
                parcel.appendInt32Array(insetsTypes)
                if let insetsProviderFrame {
                    parcel.append(Int32(1))
                    try insetsProviderFrame.write(to: &parcel)
                } else {
                    parcel.append(Int32(0))
                }
            }
            if release >= .android14 { try parcel.appendPresent(insetsFrameProvider) }
            if release >= .android15 { parcel.appendToken(insetsFrameOwner) }
            parcel.append(toTop)
            if release >= .android12L { parcel.append(reparentsTopOnly) }
            if release >= .android12L, release < .android14 { parcel.append(movesAdjacentTogether) }
            guard release >= .android12 else { return }
            parcel.appendInt32Array(windowingModes)
            parcel.appendInt32Array(activityTypes)
            try parcel.appendBundle(launchOptions)
            if release >= .android16 { try parcel.appendBundle(appCompatOptions) }
            guard release >= .android12L else { return }
            try parcel.appendPresent(activityIntent)
            if release >= .android14 {
                try parcel.appendPresent(taskFragmentOperation)
            } else {
                try parcel.appendPresent(taskFragmentCreationParams)
            }
            if release >= .android16 { try parcel.appendPresent(keyguardState) }
            try parcel.appendPresent(pendingIntent)
            guard release >= .android13 else { return }
            try parcel.appendPresent(shortcutInfo)
            guard release >= .android14 else { return }
            parcel.append(isAlwaysOnTop)
            parcel.append(reparentsLeafTaskIfRelaunch)
            guard release >= .android16 else { return }
            parcel.append(isTrimmableFromRecents)
            parcel.append(excludeInsetsTypes)
            parcel.append(isLaunchAdjacentDisabled)
            try parcel.appendPresent(safeRegionBounds)
        }
    }

    /// The changes, in the order they are written.
    public var changes: [Entry] = []
    public var hierarchyOps: [HierarchyOp] = []

    /// Android 12L added it, as it did the next.
    public var errorCallbackToken: BinderToken?

    /// The `ITaskFragmentOrganizer` applying the transaction.
    public var taskFragmentOrganizer: BinderToken?

    public init(changes: [Entry] = [], hierarchyOps: [HierarchyOp] = []) {
        self.changes = changes
        self.hierarchyOps = hierarchyOps
    }

    private static let changeClassName = "android.window.WindowContainerTransaction$Change"
    private static let hierarchyOpClassName = "android.window.WindowContainerTransaction$HierarchyOp"

    /// `VAL_NULL`, `VAL_PARCELABLE` and `VAL_IBINDER`.
    private static let nullValue: Int32 = -1
    private static let parcelableValue: Int32 = 4
    private static let binderValue: Int32 = 15

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        // `readMap`: a count, then each key and value as `readValue` reads them.
        for _ in 0 ..< max(try reader.readInt32(), 0) {
            let keyType = try reader.readInt32()
            guard keyType == Self.binderValue else { throw WindowContainerTransactionError.unexpectedValue(keyType) }
            guard let container = try reader.readContainer() else { throw ParcelError.invalidLength(-1) }
            let valueType = try reader.readInt32()
            guard valueType == Self.parcelableValue else { throw WindowContainerTransactionError.unexpectedValue(valueType) }
            if release >= .android13 {
                let length = try reader.readInt32()
                guard length >= 0 else { throw ParcelError.invalidLength(length) }
                var parcel = Parcel()
                parcel.appendRaw(Array(try reader.read(count: Int(length))))
                var value = parcel.reader()
                changes.append(Entry(container: container, change: try Self.readChange(&value)))
            } else {
                changes.append(Entry(container: container, change: try Self.readChange(&reader)))
            }
        }
        if release >= .android13 {
            hierarchyOps = try reader.readTypedArray(HierarchyOp.self) ?? []
        } else {
            // `readList`: each a `VAL_PARCELABLE`, in place before Android 13.
            hierarchyOps = try reader.readArray { reader -> HierarchyOp? in
                let type = try reader.readInt32()
                if type == Self.nullValue { return nil }
                guard type == Self.parcelableValue else { throw WindowContainerTransactionError.unexpectedValue(type) }
                let name = try reader.readString()
                guard name == Self.hierarchyOpClassName else {
                    throw ParcelableClassError(expected: Self.hierarchyOpClassName, actual: name ?? "null")
                }
                return try HierarchyOp(from: &reader)
            }?.compactMap { $0 } ?? []
        }
        if release >= .android12L {
            errorCallbackToken = try reader.readToken()
            taskFragmentOrganizer = try reader.readToken()
        }
    }

    private static func readChange(_ reader: inout Parcel.Reader) throws -> Change {
        let name = try reader.readString()
        guard name == changeClassName else { throw ParcelableClassError(expected: changeClassName, actual: name ?? "null") }
        return try Change(from: &reader)
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(Int32(changes.count))
        for entry in changes {
            parcel.append(Self.binderValue)
            parcel.appendStrongBinder(entry.container.binder)
            parcel.append(Self.parcelableValue)
            var value = Parcel()
            value.append(Self.changeClassName)
            try entry.change.write(to: &value)
            if release >= .android13 { parcel.append(Int32(value.bytes.count)) }
            parcel.appendRaw(value.bytes)
        }
        if release >= .android13 {
            try parcel.appendTypedArray(hierarchyOps)
        } else {
            parcel.append(Int32(hierarchyOps.count))
            for op in hierarchyOps {
                parcel.append(Self.parcelableValue)
                parcel.append(Self.hierarchyOpClassName)
                try op.write(to: &parcel)
            }
        }
        if release >= .android12L {
            parcel.appendToken(errorCallbackToken)
            parcel.appendToken(taskFragmentOrganizer)
        }
    }
}

/// Errors reading a ``WindowContainerTransaction``.
public enum WindowContainerTransactionError: Error, Equatable, Sendable {

    /// A `SurfaceControl.Transaction`, which is native data this library
    /// cannot read, is present.
    case surfaceTransaction

    /// A change map key or value, or a pre-Android 13 operation, has this
    /// `VAL_*` type where a binder or parcelable was expected.
    case unexpectedValue(Int32)
}

extension Parcel.Reader {

    /// `readStrongBinder` as a window container.
    mutating func readContainer() throws -> WindowContainerToken? {
        try readStrongBinder().map(WindowContainerToken.init(binder:))
    }
}
