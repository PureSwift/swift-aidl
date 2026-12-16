import Binder

/// A namespace for types nested in `android.view.textclassifier.TextSelection`.
public enum TextSelection {}

extension TextSelection {

    /// `android.view.textclassifier.TextSelection.Request`: asks how far to
    /// extend a selection.
    ///
    /// Matches `Request.writeToParcel` for ``AndroidRelease/current``.
    public struct Request: BinderParcelable, Equatable, Sendable {

        public var text: CharSequence?

        /// In UTF-16 code units.
        public var startIndex: Int32

        /// In UTF-16 code units.
        public var endIndex: Int32

        /// The languages the text may be in, the likeliest first.
        public var defaultLocales: LocaleList?

        public var extras: Bundle? = Bundle()

        /// Filled in by the system.
        public var systemTextClassifierMetadata: SystemTextClassifierMetadata?

        /// Also classify what the answer selects. Android 12 and later.
        public var includeTextClassification = false

        public init(
            text: CharSequence?, startIndex: Int32, endIndex: Int32, defaultLocales: LocaleList? = nil,
            includeTextClassification: Bool = false
        ) {
            self.text = text
            self.startIndex = startIndex
            self.endIndex = endIndex
            self.defaultLocales = defaultLocales
            self.includeTextClassification = includeTextClassification
        }

        public init(from reader: inout Parcel.Reader) throws {
            let release = AndroidRelease.current
            text = try reader.readCharSequence()
            startIndex = try reader.readInt32()
            endIndex = try reader.readInt32()
            defaultLocales = try reader.readParcelable(LocaleList.self)
            extras = try reader.readBundle()
            systemTextClassifierMetadata = try reader.readParcelable(SystemTextClassifierMetadata.self)
            if release >= .android12 { includeTextClassification = try reader.readBool() }
        }

        public func write(to parcel: inout Parcel) throws {
            let release = AndroidRelease.current
            try parcel.appendCharSequence(text)
            parcel.append(startIndex)
            parcel.append(endIndex)
            try parcel.appendParcelable(defaultLocales)
            try parcel.appendBundle(extras)
            try parcel.appendParcelable(systemTextClassifierMetadata)
            if release >= .android12 { parcel.append(includeTextClassification) }
        }
    }
}
