import Binder

/// `android.media.MediaSyncEvent`: what a recording waits for before it
/// starts. A parcelable since Android 12.
///
/// Matches `MediaSyncEvent.writeToParcel`, unchanged from Android 12 through
/// 16: the type, then the audio session, as `int32`s.
public struct MediaSyncEvent: BinderParcelable, Hashable, Sendable {

    /// `MediaSyncEvent.SYNC_EVENT_*`.
    public var type: Int32
    public var audioSessionId: Int32

    public init(type: Int32 = 0, audioSessionId: Int32 = 0) {
        self.type = type
        self.audioSessionId = audioSessionId
    }

    public init(from reader: inout Parcel.Reader) throws {
        type = try reader.readInt32()
        audioSessionId = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(type)
        parcel.append(audioSessionId)
    }
}
