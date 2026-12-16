import Binder

/// `android.os.WakeLockStats`: what has kept the device awake.
///
/// Matches `WakeLockStats.writeToParcel` for ``AndroidRelease/current``, from
/// Android 13, which added it.
public struct WakeLockStats: BinderParcelable, Hashable, Sendable {

    public var wakeLocks: [WakeLock] = []

    /// Android 15 and later.
    public var aggregatedWakeLocks: [WakeLock] = []

    public init(wakeLocks: [WakeLock] = [], aggregatedWakeLocks: [WakeLock] = []) {
        self.wakeLocks = wakeLocks
        self.aggregatedWakeLocks = aggregatedWakeLocks
    }

    /// `android.os.WakeLockStats.WakeLock`: a partial wake lock of an app.
    ///
    /// Matches `WakeLock.writeToParcel` for ``AndroidRelease/current``.
    public struct WakeLock: BinderParcelable, Hashable, Sendable {

        public var uid: Int32
        public var name: String?

        /// The sum of several. Android 15 and later.
        public var isAggregated = false

        public var total = WakeLockData()

        /// The part of it in the background. Android 15 and later.
        public var background = WakeLockData()

        public init(uid: Int32, name: String?) {
            self.uid = uid
            self.name = name
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            uid = try reader.readInt32()
            name = try reader.readString()
            if release >= .android15 { isAggregated = try reader.readBool() }
            total = try WakeLockData(from: &reader)
            if release >= .android15 { background = try WakeLockData(from: &reader) }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(uid)
            parcel.appendOptionalString(name)
            if release >= .android15 { parcel.append(isAggregated) }
            try total.write(to: &parcel)
            if release >= .android15 { try background.write(to: &parcel) }
        }
    }

    /// How often and how long a wake lock was held.
    public struct WakeLockData: BinderParcelable, Hashable, Sendable {

        public var timesAcquired: Int32 = 0
        public var totalTimeHeldMillis: Int64 = 0

        /// How long it has been held since it was last taken, or `0` if it is not
        /// held.
        public var timeHeldMillis: Int64 = 0

        public init(timesAcquired: Int32 = 0, totalTimeHeldMillis: Int64 = 0, timeHeldMillis: Int64 = 0) {
            self.timesAcquired = timesAcquired
            self.totalTimeHeldMillis = totalTimeHeldMillis
            self.timeHeldMillis = timeHeldMillis
        }

        public init(from reader: inout Parcel.Reader) throws {
            timesAcquired = try reader.readInt32()
            totalTimeHeldMillis = try reader.readInt64()
            timeHeldMillis = try reader.readInt64()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(timesAcquired)
            parcel.append(totalTimeHeldMillis)
            parcel.append(timeHeldMillis)
        }
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        wakeLocks = try reader.readArray { try WakeLock(from: &$0) } ?? []
        if release >= .android15 {
            aggregatedWakeLocks = try reader.readArray { try WakeLock(from: &$0) } ?? []
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.append(Int32(wakeLocks.count))
        for value in wakeLocks { try value.write(to: &parcel) }
        if release >= .android15 {
            parcel.append(Int32(aggregatedWakeLocks.count))
            for value in aggregatedWakeLocks { try value.write(to: &parcel) }
        }
    }
}
