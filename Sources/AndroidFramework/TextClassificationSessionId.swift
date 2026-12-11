import Binder

/// `android.view.textclassifier.TextClassificationSessionId`: identifies a
/// text classification session.
///
/// Matches `TextClassificationSessionId.writeToParcel`: the ID as a
/// `String16`, then a binder token that the system uses to tell sessions
/// apart, which may be null.
public struct TextClassificationSessionId: BinderParcelable, Sendable {

    public var value: String

    public var token: (any IBinder)?

    public init(value: String, token: (any IBinder)? = nil) {
        self.value = value
        self.token = token
    }

    public init(from reader: inout Parcel.Reader) throws {
        guard let value = try reader.readString() else { throw ParcelError.invalidLength(-1) }
        self.init(value: value, token: try reader.readStrongBinder())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(value)
        parcel.appendStrongBinder(token)
    }
}

extension TextClassificationSessionId: Hashable {

    /// Equal when they have the same ID and hold the same binder object, as
    /// Java's `equals` compares the ID and the token.
    public static func == (lhs: TextClassificationSessionId, rhs: TextClassificationSessionId) -> Bool {
        lhs.value == rhs.value && lhs.token === rhs.token
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(value)
        hasher.combine(token.map(ObjectIdentifier.init))
    }
}
