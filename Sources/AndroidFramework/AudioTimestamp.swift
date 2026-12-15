import Binder

/// `android.media.AudioTimestamp`: when a frame of audio was captured or
/// played. A parcelable since Android 14.
///
/// Matches `AudioTimestamp.writeToParcel`, unchanged from Android 14 through
/// 16: the frame position, then the time, as `int64`s.
public struct AudioTimestamp: BinderParcelable, Hashable, Sendable {

    /// Frames since the stream started.
    public var framePosition: Int64

    /// Nanoseconds, by default of `CLOCK_MONOTONIC`.
    public var nanoTime: Int64

    public init(framePosition: Int64, nanoTime: Int64) {
        self.framePosition = framePosition
        self.nanoTime = nanoTime
    }

    public init(from reader: inout Parcel.Reader) throws {
        framePosition = try reader.readInt64()
        nanoTime = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(framePosition)
        parcel.append(nanoTime)
    }
}
