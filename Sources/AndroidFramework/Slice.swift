import Binder

/// `android.app.slice.Slice`: a piece of an app's interface that another app
/// shows, as a tree of texts, images and actions.
///
/// Matches `Slice.writeToParcel` for ``AndroidRelease/current``: the hints,
/// the items, the URI in place, then the spec behind a presence marker.
/// Android 16 writes the items as a typed array, earlier releases one after
/// the other with no markers.
///
/// Slices can contain slices; more than ``ParcelNestingError/limit`` inside
/// each other throw a ``ParcelNestingError``.
public struct Slice: BinderParcelable, Equatable, Sendable {

    /// `Slice.HINT_*`, such as `"title"`: how to show all of it.
    public var hints: [String]
    public var items: [Item]
    public var uri: Uri

    /// What kind of slice this is, which says what its items mean.
    public var spec: SliceSpec?

    public init(uri: Uri, spec: SliceSpec?, items: [Item] = [], hints: [String] = []) {
        self.hints = hints
        self.items = items
        self.uri = uri
        self.spec = spec
    }

    public init(from reader: inout Parcel.Reader) throws {
        self = try Nesting.deeper(&reader) { try Self(contentsFrom: &$0) }
    }

    private init(contentsFrom reader: inout Parcel.Reader) throws {
        hints = try reader.readStringArray()?.compactMap { $0 } ?? []
        if AndroidRelease.current >= .android16 {
            items = try reader.readTypedArray(Item.self) ?? []
        } else {
            items = try reader.readArray { try Item(from: &$0) } ?? []
        }
        uri = try Uri(from: &reader)
        spec = try reader.readPresent(SliceSpec.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendStringArray(hints)
        if AndroidRelease.current >= .android16 {
            try parcel.appendTypedArray(items)
        } else {
            parcel.append(Int32(items.count))
            for item in items { try item.write(to: &parcel) }
        }
        try uri.write(to: &parcel)
        try parcel.appendPresent(spec)
    }
}

extension Slice {

    /// `android.app.slice.SliceItem`: one thing in a ``Slice``.
    ///
    /// Matches `SliceItem.writeToParcel`, unchanged from Android 11 through
    /// 16: the hints, the format and the subtype, then the content in place,
    /// which the format gives the type of.
    public struct Item: BinderParcelable, Equatable, Sendable {

        /// `Slice.HINT_*`, such as `"title"`: how to show it.
        public var hints: [String]

        /// `Slice.SUBTYPE_*`, such as `"color"`: what it means.
        public var subtype: String?

        public var content: Content

        /// What follows the name of the type in the format, starting with a
        /// slash. Java allows it there, but leaves it empty itself.
        public var formatSuffix = ""

        public init(_ content: Content, subtype: String? = nil, hints: [String] = []) {
            self.hints = hints
            self.subtype = subtype
            self.content = content
        }

        public init(from reader: inout Parcel.Reader) throws {
            hints = try reader.readStringArray()?.compactMap { $0 } ?? []
            let format = try reader.readString()
            subtype = try reader.readString()
            guard let format else { throw SliceError.unknownFormat(nil) }
            let type = format.prefix { $0 != "/" }
            formatSuffix = String(format[type.endIndex...])
            content = try Content(format: String(type), from: &reader)
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendStringArray(hints)
            parcel.append(content.format + formatSuffix)
            parcel.appendOptionalString(subtype)
            try content.write(to: &parcel)
        }
    }

    /// What an ``Item`` holds: `SliceItem.FORMAT_*`.
    public indirect enum Content: Equatable, Sendable {

        case slice(Slice)
        case text(CharSequence?)
        case image(Icon)

        /// An intent to send, and what to show for it.
        case action(PendingIntent, Slice)
        case int(Int32)
        case long(Int64)
        case remoteInput(RemoteInput)
        case bundle(Bundle)

        /// The name of the type in the format.
        var format: String {
            switch self {
            case .slice: "slice"
            case .text: "text"
            case .image: "image"
            case .action: "action"
            case .int: "int"
            case .long: "long"
            case .remoteInput: "input"
            case .bundle: "bundle"
            }
        }

        init(format: String, from reader: inout Parcel.Reader) throws {
            switch format {
            case "slice": self = .slice(try Slice(from: &reader))
            case "text": self = .text(try reader.readCharSequence())
            case "image": self = .image(try Icon(from: &reader))
            case "action": self = .action(try PendingIntent(from: &reader), try Slice(from: &reader))
            case "int": self = .int(try reader.readInt32())
            case "long": self = .long(try reader.readInt64())
            case "input": self = .remoteInput(try RemoteInput(from: &reader))
            case "bundle": self = .bundle(try reader.readRequiredBundle())
            default: throw SliceError.unknownFormat(format)
            }
        }

        func write(to parcel: inout Parcel) throws {
            switch self {
            case let .slice(slice): try slice.write(to: &parcel)
            case let .text(text): try parcel.appendCharSequence(text)
            case let .image(icon): try icon.write(to: &parcel)
            case let .action(intent, slice):
                try intent.write(to: &parcel)
                try slice.write(to: &parcel)
            case let .int(value): parcel.append(value)
            case let .long(value): parcel.append(value)
            case let .remoteInput(input): try input.write(to: &parcel)
            case let .bundle(bundle): try parcel.appendBundle(bundle)
            }
        }
    }
}

/// Errors reading a ``Slice``.
public enum SliceError: Error, Equatable, Sendable {

    /// An item in a format that is not one of `SliceItem.FORMAT_*`.
    case unknownFormat(String?)
}
