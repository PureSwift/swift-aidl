import Binder

/// A namespace for types nested in `android.view.textclassifier.TextLanguage`.
public enum TextLanguage {}

extension TextLanguage {

    /// `android.view.textclassifier.TextLanguage.Request`: asks which language
    /// some text is in.
    ///
    /// Matches `Request.writeToParcel`, unchanged from Android 11 through 16.
    public struct Request: BinderParcelable, Equatable, Sendable {

        public var text: CharSequence?
        public var extras: Bundle? = Bundle()

        /// Filled in by the system.
        public var systemTextClassifierMetadata: SystemTextClassifierMetadata?

        public init(text: CharSequence?) {
            self.text = text
        }

        public init(from reader: inout Parcel.Reader) throws {
            text = try reader.readCharSequence()
            extras = try reader.readBundle()
            systemTextClassifierMetadata = try reader.readParcelable(SystemTextClassifierMetadata.self)
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendCharSequence(text)
            try parcel.appendBundle(extras)
            try parcel.appendParcelable(systemTextClassifierMetadata)
        }
    }
}
