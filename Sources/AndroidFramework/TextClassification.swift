import Binder

/// A namespace for types nested in `android.view.textclassifier.TextClassification`.
public enum TextClassification {}

extension TextClassification {

    /// `android.view.textclassifier.TextClassification.Request`: asks what a part
    /// of some text is.
    ///
    /// Matches `Request.writeToParcel`, unchanged from Android 11 through 16.
    public struct Request: BinderParcelable, Equatable, Sendable {

        public var text: CharSequence?

        /// In UTF-16 code units.
        public var startIndex: Int32

        /// In UTF-16 code units.
        public var endIndex: Int32

        /// The languages the text may be in, the likeliest first.
        public var defaultLocales: LocaleList?

        /// When the text was written, in ISO 8601 with a zone, such as
        /// `"2026-01-02T03:04:05Z[UTC]"`. Dates in the text are relative to it.
        public var referenceTime: String?

        public var extras: Bundle? = Bundle()

        /// Filled in by the system.
        public var systemTextClassifierMetadata: SystemTextClassifierMetadata?

        public init(
            text: CharSequence?, startIndex: Int32, endIndex: Int32, defaultLocales: LocaleList? = nil,
            referenceTime: String? = nil
        ) {
            self.text = text
            self.startIndex = startIndex
            self.endIndex = endIndex
            self.defaultLocales = defaultLocales
            self.referenceTime = referenceTime
        }

        public init(from reader: inout Parcel.Reader) throws {
            text = try reader.readCharSequence()
            startIndex = try reader.readInt32()
            endIndex = try reader.readInt32()
            defaultLocales = try reader.readParcelable(LocaleList.self)
            referenceTime = try reader.readString()
            extras = try reader.readBundle()
            systemTextClassifierMetadata = try reader.readParcelable(SystemTextClassifierMetadata.self)
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendCharSequence(text)
            parcel.append(startIndex)
            parcel.append(endIndex)
            try parcel.appendParcelable(defaultLocales)
            parcel.appendOptionalString(referenceTime)
            try parcel.appendBundle(extras)
            try parcel.appendParcelable(systemTextClassifierMetadata)
        }
    }
}
