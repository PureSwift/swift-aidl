import Binder

/// A parcel nests values too deeply to read, such as bundles inside bundles.
///
/// The sender decides how deep values go, and each level takes stack, so
/// without a limit a small parcel could crash the process that reads it. Java
/// has no such limit for most types.
public struct ParcelNestingError: Error, Equatable, Sendable {

    /// How many values may be inside each other.
    ///
    /// Low enough that reading, comparing and writing them fits the 512 KB
    /// stack of a secondary thread, even in a debug build.
    public static let limit = 24

    public init() {}
}

/// How deep the value being read is inside others that can contain their own
/// kind, directly or through other types.
///
/// Every such type reads its contents in ``deeper(_:_:)``, so the limit covers
/// any mix of them, such as a bundle in an intent in a bundle.
enum Nesting {

    @TaskLocal private static var depth = 0

    static func deeper<Result>(
        _ reader: inout Parcel.Reader, _ body: (inout Parcel.Reader) throws -> Result
    ) throws -> Result {
        guard depth < ParcelNestingError.limit else { throw ParcelNestingError() }
        return try $depth.withValue(depth + 1) { try body(&reader) }
    }
}
