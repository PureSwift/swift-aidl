import Binder

/// `android.media.AudioAttributes`: what a sound is for, such as a
/// notification or an alarm.
///
/// Matches `AudioAttributes.writeToParcel`, the same from Android 11 through
/// 16: the usage, content type, source and flags, then the tags (as a string
/// array, or as one formatted string when flattened), then an optional bundle.
public struct AudioAttributes: BinderParcelable, Equatable, Sendable {

    /// `USAGE_*`, such as `5` for notifications.
    public var usage: Int32 = 0

    /// `CONTENT_TYPE_*`, such as `4` for sonification.
    public var contentType: Int32 = 0

    /// `MediaRecorder.AudioSource` value, or `-1` for none.
    public var source: Int32 = -1

    /// `FLAG_*` bits.
    public var flags: Int32 = 0

    public var tags: [String] = []

    /// The tags joined into one string, written instead of ``tags`` when set,
    /// as Java does with `FLATTEN_TAGS`.
    public var formattedTags: String?

    public var bundle: Bundle?

    public init(usage: Int32 = 0, contentType: Int32 = 0, flags: Int32 = 0) {
        self.usage = usage
        self.contentType = contentType
        self.flags = flags
    }

    public init(from reader: inout Parcel.Reader) throws {
        usage = try reader.readInt32()
        contentType = try reader.readInt32()
        source = try reader.readInt32()
        flags = try reader.readInt32()
        if try reader.readInt32() & Self.flattenTags != 0 {
            formattedTags = try reader.readString()
        } else {
            tags = try reader.readStringArray()?.compactMap { $0 } ?? []
        }
        switch try reader.readInt32() {
        case Self.nullBundle: bundle = nil
        case Self.validBundle: bundle = try reader.readBundle()
        case let marker: throw ParcelError.invalidLength(marker)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(usage)
        parcel.append(contentType)
        parcel.append(source)
        parcel.append(flags)
        if let formattedTags {
            parcel.append(Self.flattenTags)
            parcel.append(formattedTags)
        } else {
            parcel.append(Int32(0))
            parcel.appendStringArray(tags)
        }
        if let bundle {
            parcel.append(Self.validBundle)
            try parcel.appendBundle(bundle)
        } else {
            parcel.append(Self.nullBundle)
        }
    }

    /// `FLATTEN_TAGS`.
    static let flattenTags: Int32 = 0x1

    /// `ATTR_PARCEL_IS_NULL_BUNDLE`.
    static let nullBundle: Int32 = -1977

    /// `ATTR_PARCEL_IS_VALID_BUNDLE`.
    static let validBundle: Int32 = 1980
}
