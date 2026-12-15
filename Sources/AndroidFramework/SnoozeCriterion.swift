import Binder

/// `android.service.notification.SnoozeCriterion`: a condition a notification
/// can be snoozed until, offered by the notification assistant.
///
/// Matches `SnoozeCriterion.writeToParcel`, unchanged from Android 11 through
/// 16: the ID, explanation and confirmation, each behind a presence byte.
public struct SnoozeCriterion: BinderParcelable, Hashable, Sendable {

    public var id: String?

    /// Shown to the user as a choice. Styled text cannot be read.
    public var explanation: String?

    /// Shown once the user has chosen it. Styled text cannot be read.
    public var confirmation: String?

    public init(id: String?, explanation: String?, confirmation: String?) {
        self.id = id
        self.explanation = explanation
        self.confirmation = confirmation
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readByte() != 0 ? try reader.readString() : nil
        explanation = try reader.readByte() != 0 ? try reader.readCharSequence() : nil
        confirmation = try reader.readByte() != 0 ? try reader.readCharSequence() : nil
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(byte: id == nil ? 0 : 1)
        if let id { parcel.append(id) }
        parcel.appendPresentCharSequence(explanation)
        parcel.appendPresentCharSequence(confirmation)
    }
}
