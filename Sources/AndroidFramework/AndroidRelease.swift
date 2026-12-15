import Synchronization

/// The Android release whose parcel layouts this process reads and writes.
///
/// Many framework parcelables, such as ``PackageInfo``, ``ApplicationInfo``
/// and ``Intent``, have no length prefix and gained fields in most releases.
/// Both sides must agree on the layout, or every field after the first
/// difference is misread. Set ``current`` once, before the first transaction,
/// to the release of the device you talk to:
///
/// ```swift
/// AndroidRelease.current = AndroidRelease(apiLevel: 34)!
/// ```
///
/// The default is ``android16``.
public enum AndroidRelease: Int, Comparable, CaseIterable, Sendable {

    /// Android 11 (API 30).
    case android11 = 30

    /// Android 12 (API 31).
    case android12 = 31

    /// Android 12L (API 32).
    ///
    /// Only ``MotionEvent`` follows this release's own changes so far. These
    /// also changed, but are still read and written as on ``android12``, so
    /// they are misread on a 12L device: ``DisplayAreaInfo``, ``PromptInfo``,
    /// ``RemoteViews``, ``RunningTaskInfo``, ``WallpaperInfo``,
    /// ``WindowContainerTransaction``, `WindowManager.LayoutParams`, and
    /// `StyleSpan` in styled text.
    case android12L = 32

    /// Android 13 (API 33).
    case android13 = 33

    /// Android 14 (API 34).
    case android14 = 34

    /// Android 15 (API 35).
    case android15 = 35

    /// Android 16 (API 36), and later releases until they are added here.
    case android16 = 36

    /// The release for an Android API level, or `nil` before Android 11.
    public init?(apiLevel: Int) {
        guard let release = Self.allCases.last(where: { $0.rawValue <= apiLevel }) else { return nil }
        self = release
    }

    public static func < (lhs: AndroidRelease, rhs: AndroidRelease) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    /// The release this process reads and writes parcels for.
    public static var current: AndroidRelease {
        get { scoped ?? AndroidRelease(rawValue: storage.load(ordering: .relaxed)) ?? .android16 }
        set { storage.store(newValue.rawValue, ordering: .relaxed) }
    }

    /// Overrides ``current`` for one task, for tests.
    @TaskLocal static var scoped: AndroidRelease?
}

private let storage = Atomic<Int>(AndroidRelease.android16.rawValue)
