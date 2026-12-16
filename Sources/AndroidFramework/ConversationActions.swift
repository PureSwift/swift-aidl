import Binder

/// A namespace for types nested in `android.view.textclassifier.ConversationActions`.
public enum ConversationActions {}

extension ConversationActions {

    /// `android.view.textclassifier.ConversationActions.Message`: a message in a
    /// conversation.
    ///
    /// Matches `Message.writeToParcel`, unchanged from Android 11 through 16.
    public struct Message: JavaParcelable, Equatable {

        public static var javaClassName: String { "android.view.textclassifier.ConversationActions$Message" }

        public var author: Person?

        /// When it was written, in ISO 8601 with an offset, such as
        /// `"2026-01-02T03:04:05Z[UTC]"`.
        public var referenceTime: String?

        public var text: CharSequence?
        public var extras: Bundle? = Bundle()

        public init(author: Person?, text: CharSequence? = nil, referenceTime: String? = nil) {
            self.author = author
            self.text = text
            self.referenceTime = referenceTime
        }

        public init(from reader: inout Parcel.Reader) throws {
            author = try reader.readParcelable(Person.self)
            referenceTime = try reader.readInt32() == 0 ? nil : try reader.readString()
            text = try reader.readCharSequence()
            extras = try reader.readBundle()
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendParcelable(author)
            parcel.appendPresentString(referenceTime)
            try parcel.appendCharSequence(text)
            try parcel.appendBundle(extras)
        }
    }

    /// `android.view.textclassifier.ConversationActions.Request`: asks what can
    /// be done about a conversation.
    ///
    /// Matches `Request.writeToParcel`, unchanged from Android 11 through 16.
    public struct Request: BinderParcelable, Equatable, Sendable {

        /// The oldest first.
        public var conversation: [Message]

        public var entityConfig: TextClassifier.EntityConfig?

        /// Or `-1` for no limit.
        public var maxSuggestions: Int32 = -1

        /// Such as `"notification"`, where the actions are shown.
        public var hints: [String] = []

        public var extras: Bundle? = Bundle()

        /// Filled in by the system.
        public var systemTextClassifierMetadata: SystemTextClassifierMetadata?

        public init(
            conversation: [Message], entityConfig: TextClassifier.EntityConfig? = .init(), maxSuggestions: Int32 = -1,
            hints: [String] = []
        ) {
            self.conversation = conversation
            self.entityConfig = entityConfig
            self.maxSuggestions = maxSuggestions
            self.hints = hints
        }

        public init(from reader: inout Parcel.Reader) throws {
            conversation = try reader.readParcelableArray(Message.self) ?? []
            entityConfig = try reader.readParcelable(TextClassifier.EntityConfig.self)
            maxSuggestions = try reader.readInt32()
            hints = try reader.readStringArray()?.compactMap { $0 } ?? []
            extras = try reader.readBundle()
            systemTextClassifierMetadata = try reader.readParcelable(SystemTextClassifierMetadata.self)
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendParcelableArray(conversation)
            try parcel.appendParcelable(entityConfig)
            parcel.append(maxSuggestions)
            parcel.appendStringArray(hints)
            try parcel.appendBundle(extras)
            try parcel.appendParcelable(systemTextClassifierMetadata)
        }
    }
}
