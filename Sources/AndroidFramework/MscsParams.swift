import Binder

/// `android.net.wifi.MscsParams`: what to ask a Wi-Fi access point for, so
/// that it gives downlink traffic the priority of the uplink.
///
/// Matches `MscsParams.writeToParcel`, unchanged from Android 15, which added
/// it, through 16.
public struct MscsParams: BinderParcelable, Hashable, Sendable {

    /// `FRAME_CLASSIFIER_*` bits: what tells streams apart.
    public var frameClassifierFields: Int32

    /// A bit for each user priority to mirror.
    public var userPriorityBitmap: Int32 = 0xC0

    public var userPriorityLimit: Int32 = 7
    public var streamTimeoutMicros: Int32 = 0

    public init(
        frameClassifierFields: Int32, userPriorityBitmap: Int32 = 0xC0, userPriorityLimit: Int32 = 7,
        streamTimeoutMicros: Int32 = 0
    ) {
        self.frameClassifierFields = frameClassifierFields
        self.userPriorityBitmap = userPriorityBitmap
        self.userPriorityLimit = userPriorityLimit
        self.streamTimeoutMicros = streamTimeoutMicros
    }

    public init(from reader: inout Parcel.Reader) throws {
        frameClassifierFields = try reader.readInt32()
        userPriorityBitmap = try reader.readInt32()
        userPriorityLimit = try reader.readInt32()
        streamTimeoutMicros = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(frameClassifierFields)
        parcel.append(userPriorityBitmap)
        parcel.append(userPriorityLimit)
        parcel.append(streamTimeoutMicros)
    }
}
