import Binder

/// `android.view.RemoteAnimationAdapter`: asks for a transition to be animated
/// by another process.
///
/// Matches `RemoteAnimationAdapter.writeToParcel` for
/// ``AndroidRelease/current``: the runner, the two times and whether a change
/// needs a snapshot; Android 12L adds the calling application.
public struct RemoteAnimationAdapter: BinderParcelable, Sendable {

    /// The `IRemoteAnimationRunner` that animates.
    public var runner: (any IBinder)?

    /// How long the animation takes, in milliseconds.
    public var duration: Int64

    /// How long to wait before the status bar changes, in milliseconds.
    public var statusBarTransitionDelay: Int64

    /// A window that changes size is given with a picture of it from before.
    public var changeNeedsSnapshot: Bool

    /// The `IApplicationThread` of the app that animates. Android 12L and
    /// later.
    public var callingApplication: (any IBinder)?

    public init(
        runner: (any IBinder)?, duration: Int64, statusBarTransitionDelay: Int64, changeNeedsSnapshot: Bool = false,
        callingApplication: (any IBinder)? = nil
    ) {
        self.runner = runner
        self.duration = duration
        self.statusBarTransitionDelay = statusBarTransitionDelay
        self.changeNeedsSnapshot = changeNeedsSnapshot
        self.callingApplication = callingApplication
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            runner: try reader.readStrongBinder(), duration: try reader.readInt64(),
            statusBarTransitionDelay: try reader.readInt64(), changeNeedsSnapshot: try reader.readBool()
        )
        if AndroidRelease.current >= .android12L { callingApplication = try reader.readStrongBinder() }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStrongBinder(runner)
        parcel.append(duration)
        parcel.append(statusBarTransitionDelay)
        parcel.append(changeNeedsSnapshot)
        if AndroidRelease.current >= .android12L { parcel.appendStrongBinder(callingApplication) }
    }
}

extension RemoteAnimationAdapter: Equatable {

    /// Equal when they hold the same binder objects and their fields match.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.runner === rhs.runner && lhs.duration == rhs.duration
            && lhs.statusBarTransitionDelay == rhs.statusBarTransitionDelay
            && lhs.changeNeedsSnapshot == rhs.changeNeedsSnapshot
            && lhs.callingApplication === rhs.callingApplication
    }
}

/// `android.view.RemoteAnimationDefinition`: which transitions another process
/// animates.
///
/// Matches `RemoteAnimationDefinition.writeToParcel` for
/// ``AndroidRelease/current``: a count, then each transition and its entry.
/// Android 11 writes the entry's adapter by Java class name, and later releases
/// as a typed object.
public struct RemoteAnimationDefinition: BinderParcelable, Equatable, Sendable {

    /// The adapters by `WindowManager.TRANSIT_*`, or from Android 12
    /// `TRANSIT_OLD_*`.
    public var entries: [Int32: Entry]

    public init(_ entries: [Int32: Entry] = [:]) {
        self.entries = entries
    }

    /// `RemoteAnimationDefinition.RemoteAnimationAdapterEntry`.
    public struct Entry: BinderParcelable, Equatable, Sendable {

        public var adapter: RemoteAnimationAdapter?

        /// `WindowConfiguration.ACTIVITY_TYPE_*` of the activities to animate,
        /// or `0` for all.
        public var activityTypeFilter: Int32

        public init(_ adapter: RemoteAnimationAdapter?, activityTypeFilter: Int32 = 0) {
            self.adapter = adapter
            self.activityTypeFilter = activityTypeFilter
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(
                try reader.readNamedOrPresent(RemoteAnimationAdapter.self), activityTypeFilter: try reader.readInt32()
            )
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendNamedOrPresent(adapter)
            parcel.append(activityTypeFilter)
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        var entries = [Int32: Entry]()
        _ = try reader.readArray {
            let transition = try $0.readInt32()
            entries[transition] = try $0.readPresent(Entry.self)
        }
        self.init(entries)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(entries.count))
        for (transition, entry) in entries.sorted(by: { $0.key < $1.key }) {
            parcel.append(transition)
            try parcel.appendPresent(entry)
        }
    }
}

// MARK: - Encoding

extension Parcel {

    /// What the remote animation types write as a `writeParcelable` on Android
    /// 11 and a `writeTypedObject` later.
    mutating func appendNamedOrPresent(_ value: (some JavaParcelable)?) throws {
        if AndroidRelease.current >= .android12 {
            try appendPresent(value)
        } else {
            try appendParcelable(value)
        }
    }
}

extension Parcel.Reader {

    /// Reads what ``Parcel/appendNamedOrPresent(_:)`` writes.
    mutating func readNamedOrPresent<Element: JavaParcelable>(_ type: Element.Type) throws -> Element? {
        AndroidRelease.current >= .android12 ? try readPresent(Element.self) : try readParcelable(Element.self)
    }
}
