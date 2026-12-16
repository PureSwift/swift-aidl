import Binder

/// A namespace for types nested in `android.view.textclassifier.TextClassifier`.
public enum TextClassifier {}

extension TextClassifier {

    /// `android.view.textclassifier.TextClassifier.EntityConfig`: which types of
    /// entity, such as `"url"`, to look for.
    ///
    /// Matches `EntityConfig.writeToParcel`, unchanged from Android 11 through
    /// 16.
    public struct EntityConfig: JavaParcelable, Hashable {

        public static var javaClassName: String { "android.view.textclassifier.TextClassifier$EntityConfig" }

        /// Types to look for besides those of the classifier.
        public var includedTypes: [String] = []

        /// Types to leave out, even if they are in ``includedTypes``.
        public var excludedTypes: [String] = []

        /// Such as `"android.text_is_editable"`.
        public var hints: [String] = []

        /// Look for the types that the classifier looks for by default.
        public var includeTypesFromTextClassifier = true

        public init(
            includedTypes: [String] = [], excludedTypes: [String] = [], hints: [String] = [],
            includeTypesFromTextClassifier: Bool = true
        ) {
            self.includedTypes = includedTypes
            self.excludedTypes = excludedTypes
            self.hints = hints
            self.includeTypesFromTextClassifier = includeTypesFromTextClassifier
        }

        public init(from reader: inout Parcel.Reader) throws {
            includedTypes = try reader.readStringArray()?.compactMap { $0 } ?? []
            excludedTypes = try reader.readStringArray()?.compactMap { $0 } ?? []
            hints = try reader.readStringArray()?.compactMap { $0 } ?? []
            includeTypesFromTextClassifier = try reader.readBool()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.appendStringArray(includedTypes)
            parcel.appendStringArray(excludedTypes)
            parcel.appendStringArray(hints)
            parcel.append(includeTypesFromTextClassifier)
        }
    }
}
