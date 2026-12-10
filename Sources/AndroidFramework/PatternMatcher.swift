import Binder

/// `android.os.PatternMatcher`: a simple pattern for matching strings such as
/// URI paths.
///
/// Matches `PatternMatcher.writeToParcel`: the pattern as a `String16`, the
/// type, and the parsed form, as an `int` array.
public struct PatternMatcher: BinderParcelable, Equatable, Sendable {

    /// `PATTERN_*`.
    public struct PatternType: RawRepresentable, Hashable, Sendable {
        public var rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        public static let literal = PatternType(rawValue: 0)
        public static let prefix = PatternType(rawValue: 1)
        public static let simpleGlob = PatternType(rawValue: 2)
        public static let advancedGlob = PatternType(rawValue: 3)
        public static let suffix = PatternType(rawValue: 4)
    }

    public var pattern: String?
    public var type: PatternType

    /// The pattern as `PatternMatcher` compiles it, which only advanced
    /// globs have. Kept as it arrived.
    public var parsedPattern: [Int32]?

    public init(_ pattern: String?, type: PatternType, parsedPattern: [Int32]? = nil) {
        self.pattern = pattern
        self.type = type
        self.parsedPattern = parsedPattern
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            try reader.readString(), type: PatternType(rawValue: try reader.readInt32()),
            parsedPattern: try reader.readInt32Array()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        if let pattern { parcel.append(pattern) } else { parcel.appendNullString() }
        parcel.append(type.rawValue)
        parcel.appendInt32Array(parsedPattern)
    }
}
