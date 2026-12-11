import Binder

/// `android.content.pm.verify.domain.DomainSet`: a set of web domains, as the
/// domain verification service passes them. Android 12 added it.
///
/// Matches `DomainSet.writeToParcel`, which calls
/// `DomainVerificationUtils.writeHostSet`: whether the set was too large to
/// send inline, then either the count and each domain as a `String16`, or the
/// same encoded in a separate parcel and sent as a blob, which can be in
/// shared memory.
///
/// Both forms are read. Sets are always written inline, as Java does for sets
/// under half the suggested transaction size (32 KB); a larger one may not
/// fit in a transaction.
public struct DomainSet: BinderParcelable, Hashable, Sendable {

    public var domains: Set<String>

    public init(_ domains: Set<String> = []) {
        self.domains = domains
    }

    public init(from reader: inout Parcel.Reader) throws {
        if try reader.readBool() {
            var blob = Parcel(bytes: try reader.readBlob()).reader()
            self.domains = try Self.readSet(&blob)
        } else {
            self.domains = try Self.readSet(&reader)
        }
    }

    /// Writes the domains sorted, which a reader cannot tell from Java's
    /// `ArraySet` order.
    public func write(to parcel: inout Parcel) throws {
        parcel.append(false)
        parcel.append(Int32(domains.count))
        for domain in domains.sorted() { parcel.append(domain) }
    }

    /// `readSet`: `-1` is empty, and a null string is skipped.
    private static func readSet(_ reader: inout Parcel.Reader) throws -> Set<String> {
        Set(try reader.readStringArray()?.compactMap { $0 } ?? [])
    }
}
