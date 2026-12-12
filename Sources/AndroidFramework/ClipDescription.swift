import Binder

/// `android.content.ClipDescription`: what a ``ClipData`` holds.
///
/// Matches `ClipDescription.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Changes |
/// |---|---|
/// | 11 | the label, MIME types, extras and time stamp |
/// | 12 | adds whether the text is styled, the classification status, and the entity confidences as a `Bundle` of floats |
///
/// The label is a plain `CharSequence`; a styled one cannot be read.
public struct ClipDescription: BinderParcelable, Equatable, Sendable {

    public var label: String?
    public var mimeTypes: [String]
    public var extras: PersistableBundle?

    /// Uptime milliseconds when the clip was set.
    public var timeStamp: Int64 = 0

    /// Android 12 added it, as it did the next two.
    public var isStyledText: Bool = false

    /// `CLASSIFICATION_*`; `1`, `CLASSIFICATION_NOT_PERFORMED`, by default.
    public var classificationStatus: Int32 = 1

    /// Text classifier entity types, such as `"url"`, and their confidence.
    public var entityConfidences: [String: Float] = [:]

    public init(label: String?, mimeTypes: [String]) {
        self.label = label
        self.mimeTypes = mimeTypes
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            label: try reader.readCharSequence(),
            mimeTypes: try reader.readStringArray()?.map { $0 ?? "" } ?? []
        )
        extras = try reader.readOptionalPersistableBundle()
        timeStamp = try reader.readInt64()
        guard AndroidRelease.current >= .android12 else { return }
        isStyledText = try reader.readBool()
        classificationStatus = try reader.readInt32()
        for (key, value) in try reader.readOptionalBundle()?.values ?? [:] {
            guard case let .float(confidence) = value else { throw ClipDataError.unexpectedConfidence(key) }
            entityConfidences[key] = confidence
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendCharSequence(label)
        parcel.appendStringArray(mimeTypes)
        if let extras { try extras.write(to: &parcel) } else { parcel.append(Int32(-1)) }
        parcel.append(timeStamp)
        guard AndroidRelease.current >= .android12 else { return }
        parcel.append(isStyledText)
        parcel.append(classificationStatus)
        try Bundle(entityConfidences.mapValues { .float($0) }).write(to: &parcel)
    }
}

extension Parcel.Reader {

    /// `readBundle`: `-1` for null, otherwise a bundle.
    mutating func readOptionalBundle() throws -> Bundle? {
        var peek = self
        guard try peek.readInt32() != -1 else {
            self = peek
            return nil
        }
        return try Bundle(from: &self)
    }

    /// `readPersistableBundle`: `-1` for null, otherwise a bundle.
    mutating func readOptionalPersistableBundle() throws -> PersistableBundle? {
        try readOptionalBundle().map { PersistableBundle($0.values) }
    }
}
