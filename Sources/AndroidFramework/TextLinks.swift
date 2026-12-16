import Binder

/// `android.view.textclassifier.TextLinks`: the links a text classifier found
/// in some text. Parcelable since Android 12, as a ``ClipData`` item carries it.
///
/// Matches `TextLinks.writeToParcel`, unchanged from Android 12 through 16:
/// the full text as a `String16`, the links as a typed list, and the extras.
public struct TextLinks: BinderParcelable, Equatable, Sendable {

    public var fullText: String?
    public var links: [Link]
    public var extras: Bundle?

    public init(fullText: String?, links: [Link] = [], extras: Bundle? = nil) {
        self.fullText = fullText
        self.links = links
        self.extras = extras
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            fullText: try reader.readString(),
            links: try reader.readTypedArray(Link.self) ?? [],
            extras: try reader.readOptionalBundle()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(fullText)
        try parcel.appendTypedArray(links)
        if let extras { try extras.write(to: &parcel) } else { parcel.append(Int32(-1)) }
    }

    /// `TextLinks.TextLink`: one link, from ``start`` to ``end`` in UTF-16
    /// code units.
    ///
    /// Matches `TextLink.writeToParcel`: the entity scores as an
    /// `EntityConfidence` (a count, then each entity as a `String16` and its
    /// score as a `float`), the start, the end, and the extras. Scores are
    /// written sorted by entity.
    public struct Link: BinderParcelable, Equatable, Sendable {

        /// Entity types, such as `"url"`, and their confidence.
        public var entityScores: [String: Float]
        public var start: Int32
        public var end: Int32
        public var extras: Bundle?

        public init(entityScores: [String: Float], start: Int32, end: Int32, extras: Bundle? = Bundle()) {
            self.entityScores = entityScores
            self.start = start
            self.end = end
            self.extras = extras
        }

        public init(from reader: inout Parcel.Reader) throws {
            var scores: [String: Float] = [:]
            for _ in 0 ..< max(try reader.readInt32(), 0) {
                guard let entity = try reader.readString() else { throw ParcelError.invalidLength(-1) }
                scores[entity] = try reader.readFloat()
            }
            self.init(
                entityScores: scores, start: try reader.readInt32(), end: try reader.readInt32(),
                extras: try reader.readOptionalBundle()
            )
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(Int32(entityScores.count))
            for (entity, score) in entityScores.sorted(by: { $0.key < $1.key }) {
                parcel.append(entity)
                parcel.appendFloat(score)
            }
            parcel.append(start)
            parcel.append(end)
            if let extras { try extras.write(to: &parcel) } else { parcel.append(Int32(-1)) }
        }
    }
}

extension TextLinks {

    /// `android.view.textclassifier.TextLinks.Request`: asks for the links in
    /// some text.
    ///
    /// Matches `Request.writeToParcel`, unchanged from Android 11 through 16.
    public struct Request: BinderParcelable, Equatable, Sendable {

        public var text: String?

        /// The languages the text may be in, the likeliest first.
        public var defaultLocales: LocaleList?

        public var entityConfig: TextClassifier.EntityConfig?
        public var extras: Bundle? = Bundle()

        /// When the text was written, in ISO 8601 with a zone, such as
        /// `"2026-01-02T03:04:05Z[UTC]"`. Dates in the text are relative to it.
        public var referenceTime: String?

        /// Filled in by the system.
        public var systemTextClassifierMetadata: SystemTextClassifierMetadata?

        public init(
            text: String?, defaultLocales: LocaleList? = nil, entityConfig: TextClassifier.EntityConfig? =
            nil, referenceTime: String? = nil
        ) {
            self.text = text
            self.defaultLocales = defaultLocales
            self.entityConfig = entityConfig
            self.referenceTime = referenceTime
        }

        public init(from reader: inout Parcel.Reader) throws {
            text = try reader.readString()
            defaultLocales = try reader.readParcelable(LocaleList.self)
            entityConfig = try reader.readParcelable(TextClassifier.EntityConfig.self)
            extras = try reader.readBundle()
            referenceTime = try reader.readString()
            systemTextClassifierMetadata = try reader.readParcelable(SystemTextClassifierMetadata.self)
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendOptionalString(text)
            try parcel.appendParcelable(defaultLocales)
            try parcel.appendParcelable(entityConfig)
            try parcel.appendBundle(extras)
            parcel.appendOptionalString(referenceTime)
            try parcel.appendParcelable(systemTextClassifierMetadata)
        }
    }
}
