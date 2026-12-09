import Binder

/// `android.os.WorkSource`: the apps that work is done on behalf of, for
/// battery attribution.
///
/// Matches `WorkSource.writeToParcel`:
///
/// - the number of uids as an `int32`, then the uids as an `int[]` and their
///   names as a `String[]` (or null). Java's arrays may be longer than the
///   count; only the first `count` entries are meaningful;
/// - the number of chains, or `-1` when there are none, then (unless `-1`) the
///   chains as `writeParcelableList` writes them: a count, then each chain's
///   class name followed by its fields.
public struct WorkSource: BinderParcelable, Hashable, Sendable {

    /// The uids the work is attributed to.
    public var uids: [Int32]

    /// A name for each uid, or `nil` when none were given.
    public var names: [String?]?

    /// Chains of apps the work passed through, or `nil` when none were given.
    public var chains: [WorkChain]?

    public init(uids: [Int32] = [], names: [String?]? = nil, chains: [WorkChain]? = nil) {
        self.uids = uids
        self.names = names
        self.chains = chains
    }

    public init(from reader: inout Parcel.Reader) throws {
        let count = try reader.readInt32()
        let uids = try reader.readInt32Array() ?? []
        guard count >= 0, Int(count) <= uids.count else { throw ParcelError.invalidLength(count) }
        self.uids = Array(uids.prefix(Int(count)))
        if let names = try reader.readStringArray() {
            guard Int(count) <= names.count else { throw ParcelError.invalidLength(count) }
            self.names = Array(names.prefix(Int(count)))
        } else {
            self.names = nil
        }
        guard try reader.readInt32() >= 0 else {
            self.chains = nil
            return
        }
        self.chains = try reader.readArray { reader in
            guard try reader.readString() == WorkChain.className else {
                throw ParcelError.invalidLength(-1)
            }
            return try WorkChain(from: &reader)
        } ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        if let names, names.count != uids.count {
            throw ParcelError.invalidLength(Int32(clamping: names.count))
        }
        parcel.append(Int32(uids.count))
        parcel.appendInt32Array(uids)
        parcel.appendStringArray(names)
        guard let chains else {
            parcel.append(Int32(-1))
            return
        }
        parcel.append(Int32(chains.count))
        parcel.append(Int32(chains.count))
        for chain in chains {
            parcel.append(WorkChain.className)
            try chain.write(to: &parcel)
        }
    }
}

public extension WorkSource {

    /// `WorkSource.WorkChain`: the uids, in order, that a piece of work
    /// passed through, each with a tag.
    ///
    /// Written as the count, the uids as an `int[]` and the tags as a
    /// `String[]`; as with ``WorkSource``, Java's arrays may run past the count.
    struct WorkChain: BinderParcelable, Hashable, Sendable {

        public var uids: [Int32]
        public var tags: [String?]

        public init(uids: [Int32] = [], tags: [String?] = []) {
            self.uids = uids
            self.tags = tags
        }

        public init(from reader: inout Parcel.Reader) throws {
            let count = try reader.readInt32()
            let uids = try reader.readInt32Array() ?? []
            let tags = try reader.readStringArray() ?? []
            guard count >= 0, Int(count) <= uids.count, Int(count) <= tags.count else {
                throw ParcelError.invalidLength(count)
            }
            self.uids = Array(uids.prefix(Int(count)))
            self.tags = Array(tags.prefix(Int(count)))
        }

        public func write(to parcel: inout Parcel) throws {
            guard uids.count == tags.count else { throw ParcelError.invalidLength(Int32(clamping: tags.count)) }
            parcel.append(Int32(uids.count))
            parcel.appendInt32Array(uids)
            parcel.appendStringArray(tags)
        }

        /// The class name `writeParcelable` records for each chain.
        static let className = "android.os.WorkSource$WorkChain"
    }
}
