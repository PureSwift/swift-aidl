import Binder

extension WifiScanner {

    /// `WifiScanner.ScanData`: the results of one scan.
    ///
    /// Matches `ScanData.writeToParcel` for ``AndroidRelease/current``: four
    /// `int32`s, then the results, with `writeParcelableList` before Android
    /// 16 and as a ``ParceledListSlice`` from it.
    ///
    /// From Android 16, results that do not fit in the parcel are left with
    /// the sender. ``results`` then holds those that did, and
    /// ``allResults()`` asks the sender for the rest.
    public struct ScanData: BinderParcelable, Sendable {

        public var id: Int32

        /// Why the scan may be incomplete, or `0`.
        public var flags: Int32

        /// Which buckets were scanned, as bits.
        public var bucketsScanned: Int32

        /// `WifiScanner.WIFI_BAND_*` bits.
        public var scannedBands: Int32

        /// The networks found: all of them when writing, and those that fit
        /// in the parcel when reading. See ``hasMoreResults``.
        public var results: [WifiScanResult]

        /// The received slice, kept when some results were left with the
        /// sender.
        private var resultSlice: ParceledListSlice?

        public init(
            id: Int32, flags: Int32 = 0, bucketsScanned: Int32 = 0, scannedBands: Int32 = 0,
            results: [WifiScanResult] = []
        ) {
            self.id = id
            self.flags = flags
            self.bucketsScanned = bucketsScanned
            self.scannedBands = scannedBands
            self.results = results
        }

        /// Whether the sender has results that did not fit in the parcel,
        /// which ``allResults()`` fetches.
        public var hasMoreResults: Bool { resultSlice != nil }

        /// Every result, asking the sender for those that did not fit in the
        /// parcel.
        public func allResults() async throws -> [WifiScanResult] {
            guard let resultSlice else { return results }
            return try await resultSlice.elements(as: WifiScanResult.self)
        }

        public init(from reader: inout Parcel.Reader) throws {
            id = try reader.readInt32()
            flags = try reader.readInt32()
            bucketsScanned = try reader.readInt32()
            scannedBands = try reader.readInt32()
            if AndroidRelease.current >= .android16 {
                let slice = try ParceledListSlice(from: &reader, elementType: WifiScanResult.self)
                results = try slice.inlineElements(as: WifiScanResult.self)
                if !slice.isComplete { resultSlice = slice }
            } else {
                results = try reader.readParcelableArray(WifiScanResult.self) ?? []
            }
        }

        /// Writes ``results``; results still with the sender of received data
        /// are not sent on.
        public func write(to parcel: inout Parcel) throws {
            parcel.append(id)
            parcel.append(flags)
            parcel.append(bucketsScanned)
            parcel.append(scannedBands)
            if AndroidRelease.current >= .android16 {
                try ParceledListSlice(results).write(to: &parcel)
            } else {
                // `writeParcelableList` writes the same as `writeParcelableArray`.
                try parcel.appendParcelableArray(results)
            }
        }
    }
}

extension WifiScanner.ScanData: Equatable {

    /// Equal when their fields and ``results`` are; results still with a
    /// sender are not compared.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id && lhs.flags == rhs.flags && lhs.bucketsScanned == rhs.bucketsScanned
            && lhs.scannedBands == rhs.scannedBands && lhs.results == rhs.results
            && lhs.hasMoreResults == rhs.hasMoreResults
    }
}
