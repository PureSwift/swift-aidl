import Binder

/// `android.app.ApplicationStartInfo`: how and why an app's process started,
/// and how long each step took.
///
/// Matches `ApplicationStartInfo.writeToParcel` for
/// ``AndroidRelease/current``. Android 14 added it; 15 added the package name
/// and whether the app was force-stopped, and 16 the creation time and the
/// component.
public struct ApplicationStartInfo: BinderParcelable, Equatable, Sendable {

    /// `STARTUP_STATE_*`: started (`0`), failed (`1`) or first frame drawn
    /// (`2`).
    public var startupState: Int32 = 0
    public var pid: Int32 = 0

    /// The UID the process runs as, which differs from ``packageUid`` for an
    /// isolated process.
    public var realUid: Int32 = 0

    /// The UID of the package that the process runs.
    public var packageUid: Int32 = 0

    /// The UID of the package that asked for the process.
    public var definingUid: Int32 = 0

    /// Android 15 added it.
    public var packageName: String?
    public var processName: String?

    /// `START_REASON_*`, such as the launcher (`6`) or a service (`10`).
    public var reason: Int32 = 0

    /// When each step happened, in nanoseconds of monotonic time, by
    /// `START_TIMESTAMP_*`.
    public var startupTimestamps: [Int32: Int64] = [:]

    /// `START_TYPE_*`: cold (`1`), warm (`2`) or hot (`3`).
    public var startType: Int32 = 0

    /// What started the app, if an intent did.
    public var intent: Intent?

    /// `LAUNCH_MODE_*`, the activity's launch mode.
    public var launchMode: Int32 = 0

    /// Whether the app had been force-stopped before. Android 15 added it.
    public var wasForceStopped: Bool = false

    /// When this was made, in milliseconds of monotonic time. Android 16 added
    /// it, as it did the next one.
    public var monotonicCreationTime: Int64 = 0

    /// `START_COMPONENT_*`, the kind of component that started, or `0` when
    /// unknown.
    public var startComponent: Int32 = 0

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        startupState = try reader.readInt32()
        pid = try reader.readInt32()
        realUid = try reader.readInt32()
        packageUid = try reader.readInt32()
        definingUid = try reader.readInt32()
        if release >= .android15 { packageName = try reader.readString() }
        processName = try reader.readString()
        reason = try reader.readInt32()
        let timestamps = try reader.readArray { (try $0.readInt32(), try $0.readInt64()) } ?? []
        startupTimestamps = Dictionary(timestamps) { $1 }
        startType = try reader.readInt32()
        intent = try reader.readParcelable(Intent.self)
        launchMode = try reader.readInt32()
        if release >= .android15 { wasForceStopped = try reader.readBool() }
        if release >= .android16 {
            monotonicCreationTime = try reader.readInt64()
            startComponent = try reader.readInt32()
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(startupState)
        parcel.append(pid)
        parcel.append(realUid)
        parcel.append(packageUid)
        parcel.append(definingUid)
        if release >= .android15 {
            if let packageName { parcel.append(packageName) } else { parcel.appendNullString() }
        }
        if let processName { parcel.append(processName) } else { parcel.appendNullString() }
        parcel.append(reason)
        parcel.append(Int32(startupTimestamps.count))
        for (step, time) in startupTimestamps.sorted(by: { $0.key < $1.key }) {
            parcel.append(step)
            parcel.append(time)
        }
        parcel.append(startType)
        try parcel.appendParcelable(intent)
        parcel.append(launchMode)
        if release >= .android15 { parcel.append(wasForceStopped) }
        if release >= .android16 {
            parcel.append(monotonicCreationTime)
            parcel.append(startComponent)
        }
    }
}
