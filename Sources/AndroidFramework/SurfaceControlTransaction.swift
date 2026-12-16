import Binder

public extension SurfaceControl {

    /// `SurfaceControl.Transaction`: changes to layers for the compositor to
    /// make at once.
    ///
    /// Matches `Transaction.writeToParcel` for ``AndroidRelease/current``:
    /// whether the sender still has the transaction, then the native
    /// `SurfaceComposerClient::Transaction`.
    ///
    /// Only a transaction that changes nothing is supported, which is what to
    /// send where one is required but there is nothing to change. Changes to
    /// layers and displays, and callbacks, are native data with buffers and
    /// fences in it: reading a transaction with any throws
    /// ``SurfaceControl/TransactionError/unsupportedContents``.
    struct Transaction: BinderParcelable, Equatable, Sendable {

        /// The sender closed the transaction, so it has none of the fields
        /// below. Java cannot apply or merge one like this.
        public var isReleased = false

        /// Identifies the transaction in traces. Android 14 and later.
        public var id: UInt64 = 0

        /// `1` synchronous (before Android 14), `2` animation, `8` and `16`
        /// the start and end of an early wakeup. Others are sent from Android
        /// 16 only.
        public var flags: UInt32 = 0

        /// When to apply it, in nanoseconds of the monotonic clock, or `nil`
        /// for as soon as possible.
        public var desiredPresentTime: Int64?

        /// Android 12 and later.
        public var frameTimeline = FrameTimeline()

        /// Transactions with the same token are applied in order. Android 12
        /// and later.
        public var applyToken: BinderToken?

        /// Waits for input to use the new windows. Before Android 14.
        public var synchronizesInputWindows = false

        /// The transactions merged into this one. Android 14 and later.
        public var mergedTransactionIds: [UInt64] = []

        public init() {}

        /// `FrameTimelineInfo`: the frame the transaction is for.
        public struct FrameTimeline: Hashable, Sendable {

            /// `Choreographer.FrameTimeline`'s vsync ID, or `-1` for none.
            public var vsyncId: Int64 = -1

            /// The input event it responds to, or `0` for none.
            public var inputEventId: Int32 = 0

            /// Android 13 and later.
            public var startTime: Int64 = 0

            /// Android 14 and later.
            public var isUsedForRefreshRateSelection = false

            /// The frame skipped before this one, or `-1` for none. Android 15
            /// and later.
            public var skippedVsyncId: Int64 = -1
            public var skippedStartTime: Int64 = 0

            public init() {}
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            self.init()
            guard try reader.readInt32() != 0 else {
                isReleased = true
                return
            }
            if release >= .android16 {
                id = UInt64(bitPattern: try reader.readInt64())
                flags = UInt32(bitPattern: try reader.readInt32())
            } else {
                try readSeparateFlags(from: &reader)
            }
            let presentTime = try reader.readInt64()
            if release >= .android12 {
                desiredPresentTime = try reader.readBool() ? nil : presentTime
                frameTimeline = try FrameTimeline(from: &reader)
                applyToken = try reader.readToken()
            } else {
                desiredPresentTime = presentTime == -1 ? nil : presentTime
            }
            // Whether there may be buffers, and whether to log calls.
            if release >= .android16 { _ = try reader.readBool(); _ = try reader.readBool() }
            // Displays and layers, and before Android 16 listeners between them.
            for _ in 0 ..< (release >= .android16 ? 2 : 3) { try Self.readNone(from: &reader) }
            if release >= .android12 { try Self.readNone(from: &reader) }  // focus requests
            guard release >= .android14 else {
                synchronizesInputWindows = try reader.readBool()
                return
            }
            // Window listeners and cached buffers.
            for _ in 0 ..< 2 { try Self.readNone(from: &reader) }
            mergedTransactionIds = try reader.readArray { UInt64(bitPattern: try $0.readInt64()) } ?? []
            if release >= .android16 {
                _ = try reader.readBool()  // whether there were listeners
                for _ in 0 ..< 2 { try Self.readNone(from: &reader) }
            }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            parcel.append(Int32(isReleased ? 0 : 1))
            guard !isReleased else { return }
            if release >= .android16 {
                parcel.append(Int64(bitPattern: id))
                parcel.append(Int32(bitPattern: flags))
            } else {
                writeSeparateFlags(to: &parcel)
            }
            if release >= .android12 {
                parcel.append(desiredPresentTime ?? 0)
                parcel.append(desiredPresentTime == nil)
                frameTimeline.write(to: &parcel)
                parcel.appendToken(applyToken)
            } else {
                parcel.append(desiredPresentTime ?? -1)
            }
            if release >= .android16 { parcel.append(false); parcel.append(false) }
            for _ in 0 ..< (release >= .android16 ? 2 : 3) { parcel.append(Int32(0)) }
            if release >= .android12 { parcel.append(Int32(0)) }
            guard release >= .android14 else {
                parcel.append(synchronizesInputWindows)
                return
            }
            for _ in 0 ..< 2 { parcel.append(Int32(0)) }
            parcel.append(Int32(mergedTransactionIds.count))
            for id in mergedTransactionIds { parcel.append(Int64(bitPattern: id)) }
            if release >= .android16 {
                parcel.append(false)
                for _ in 0 ..< 2 { parcel.append(Int32(0)) }
            }
        }
    }

    /// Errors reading a ``SurfaceControl/Transaction``.
    enum TransactionError: Error, Equatable, Sendable {

        /// The transaction changes something, or has callbacks.
        case unsupportedContents
    }
}

private extension SurfaceControl.Transaction {

    static let synchronous: UInt32 = 0x1
    static let animation: UInt32 = 0x2
    static let earlyWakeupStart: UInt32 = 0x8
    static let earlyWakeupEnd: UInt32 = 0x10

    /// The number of something that cannot be read.
    static func readNone(from reader: inout Parcel.Reader) throws {
        guard try reader.readInt32() == 0 else { throw SurfaceControl.TransactionError.unsupportedContents }
    }

    /// What comes before the present time until Android 15: the ID or whether
    /// to be synchronous, then a count Java uses while building, then each
    /// flag.
    mutating func readSeparateFlags(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        if release >= .android14 {
            id = UInt64(bitPattern: try reader.readInt64())
        } else if try reader.readInt32() != 0 {
            flags |= Self.synchronous
        }
        _ = try reader.readInt32()
        if try reader.readBool() { flags |= Self.animation }
        // Android 11 also has an older kind of early wakeup.
        if release < .android12 { _ = try reader.readBool() }
        if try reader.readBool() { flags |= Self.earlyWakeupStart }
        if try reader.readBool() { flags |= Self.earlyWakeupEnd }
        if release < .android14 { _ = try reader.readBool() }  // has buffers
    }

    func writeSeparateFlags(to parcel: inout Parcel) {
        let release = AndroidRelease.current
        if release >= .android14 {
            parcel.append(Int64(bitPattern: id))
        } else {
            parcel.append(Int32(flags & Self.synchronous != 0 ? 1 : 0))
        }
        parcel.append(Int32(0))
        parcel.append(flags & Self.animation != 0)
        if release < .android12 { parcel.append(false) }
        parcel.append(flags & Self.earlyWakeupStart != 0)
        parcel.append(flags & Self.earlyWakeupEnd != 0)
        if release < .android14 { parcel.append(false) }
    }
}

extension SurfaceControl.Transaction.FrameTimeline {

    /// From Android 14 it is an AIDL parcelable, which starts with its size.
    fileprivate init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.init()
        let start = reader.offset
        let size = release >= .android14 ? try reader.readInt32() : 0
        guard size >= (release >= .android14 ? 4 : 0), Int(size) <= reader.remaining + 4 else {
            throw ParcelError.invalidLength(size)
        }
        vsyncId = try reader.readInt64()
        inputEventId = try reader.readInt32()
        if release >= .android13 { startTime = try reader.readInt64() }
        guard release >= .android14 else { return }
        isUsedForRefreshRateSelection = try reader.readBool()
        if release >= .android15 {
            skippedVsyncId = try reader.readInt64()
            skippedStartTime = try reader.readInt64()
        }
        let end = start + Int(size)
        guard reader.offset <= end else { throw ParcelError.invalidLength(size) }
        _ = try reader.read(count: end - reader.offset)
    }

    fileprivate func write(to parcel: inout Parcel) {
        let release = AndroidRelease.current
        if release >= .android14 { parcel.append(Int32(release >= .android15 ? 44 : 28)) }
        parcel.append(vsyncId)
        parcel.append(inputEventId)
        if release >= .android13 { parcel.append(startTime) }
        if release >= .android14 { parcel.append(isUsedForRefreshRateSelection) }
        if release >= .android15 {
            parcel.append(skippedVsyncId)
            parcel.append(skippedStartTime)
        }
    }
}
