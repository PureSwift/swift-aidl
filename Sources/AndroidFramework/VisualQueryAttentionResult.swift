import Binder

/// `android.service.voice.VisualQueryAttentionResult`: how the user is paying
/// attention to the device. Added in Android 15.
///
/// Matches `VisualQueryAttentionResult.writeToParcel`, the same in Android 15
/// and 16: the intention, then the engagement level, as `int32`s.
public struct VisualQueryAttentionResult: BinderParcelable, Hashable, Sendable {

    /// `INTERACTION_INTENTION_AUDIO_VISUAL` (`0`) or
    /// `INTERACTION_INTENTION_VISUAL_ACCESSIBILITY` (`1`). Java refuses any
    /// other.
    public var interactionIntention: Int32

    /// From `1` to `100`. Java refuses any other.
    public var engagementLevel: Int32

    public init(interactionIntention: Int32 = 0, engagementLevel: Int32 = 100) {
        self.interactionIntention = interactionIntention
        self.engagementLevel = engagementLevel
    }

    public init(from reader: inout Parcel.Reader) throws {
        interactionIntention = try reader.readInt32()
        engagementLevel = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(interactionIntention)
        parcel.append(engagementLevel)
    }
}
