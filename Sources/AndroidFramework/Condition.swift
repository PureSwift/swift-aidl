import Binder

/// `android.service.notification.Condition`: the state of a condition a
/// Do Not Disturb rule depends on.
///
/// Matches `Condition.writeToParcel` for ``AndroidRelease/current``: the id
/// as `writeParcelable` writes a ``Uri``, the summary, first line and
/// second line as strings, the icon resource, the state, from Android 15 the
/// source, then the flags; each an `int32`.
///
/// On Android 15 the source depends on the `android.app.modes_api` flag,
/// which is enabled in the Android 15 release configuration. Java writes the
/// `Uri` behind its subclass's class name, such as
/// `android.net.Uri$StringUri`; this type writes that one and reads any.
public struct Condition: BinderParcelable, Hashable, Sendable {

    /// `STATE_*`.
    public struct State: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        public static let `false` = Self(rawValue: 0)
        public static let `true` = Self(rawValue: 1)
        public static let unknown = Self(rawValue: 2)
        public static let error = Self(rawValue: 3)
    }

    /// The condition's id, such as a `condition://` URI.
    public var id: Uri?
    public var summary: String?
    public var line1: String?
    public var line2: String?

    /// The icon's resource id.
    public var icon: Int32
    public var state: State

    /// `SOURCE_*`: what changed the state. Not written before Android 15.
    public var source: Int32

    /// `FLAG_*`.
    public var flags: Int32

    public init(
        id: Uri?, summary: String?, line1: String? = nil, line2: String? = nil, icon: Int32 = 0,
        state: State, source: Int32 = 0, flags: Int32 = 0
    ) {
        self.id = id
        self.summary = summary
        self.line1 = line1
        self.line2 = line2
        self.icon = icon
        self.state = state
        self.source = source
        self.flags = flags
    }

    /// The class names Java's `Uri` subclasses write behind.
    static let uriClassNames: Set<String> = [
        "android.net.Uri$StringUri", "android.net.Uri$OpaqueUri", "android.net.Uri$HierarchicalUri",
    ]

    public init(from reader: inout Parcel.Reader) throws {
        if let name = try reader.readString() {
            guard Self.uriClassNames.contains(name) else {
                throw ParcelableClassError(expected: "android.net.Uri$StringUri", actual: name)
            }
            id = try Uri(from: &reader)
        } else {
            id = nil
        }
        summary = try reader.readString()
        line1 = try reader.readString()
        line2 = try reader.readString()
        icon = try reader.readInt32()
        state = State(rawValue: try reader.readInt32())
        source = AndroidRelease.current >= .android15 ? try reader.readInt32() : 0
        flags = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        if let id {
            parcel.append("android.net.Uri$StringUri")
            try id.write(to: &parcel)
        } else {
            parcel.appendNullString()
        }
        parcel.appendOptionalString(summary)
        parcel.appendOptionalString(line1)
        parcel.appendOptionalString(line2)
        parcel.append(icon)
        parcel.append(state.rawValue)
        if AndroidRelease.current >= .android15 { parcel.append(source) }
        parcel.append(flags)
    }
}
