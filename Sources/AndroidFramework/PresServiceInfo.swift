import Binder

/// `com.android.ims.internal.uce.presence.PresServiceInfo`: a service that a
/// device publishes.
///
/// Matches `PresServiceInfo.writeToParcel`, unchanged from Android 11 through
/// 16: three strings, then an `int32`.
public struct PresServiceInfo: BinderParcelable, Hashable, Sendable {

    public var serviceId: String?
    public var serviceDescription: String?
    public var serviceVersion: String?

    /// `UCE_PRES_MEDIA_CAP_*`, such as
    /// `UCE_PRES_MEDIA_CAP_FULL_AUDIO_AND_VIDEO` (`2`).
    public var mediaCapability: Int32

    public init(
        serviceId: String?, serviceDescription: String? = "", serviceVersion: String? = "",
        mediaCapability: Int32 = 0
    ) {
        self.serviceId = serviceId
        self.serviceDescription = serviceDescription
        self.serviceVersion = serviceVersion
        self.mediaCapability = mediaCapability
    }

    public init(from reader: inout Parcel.Reader) throws {
        serviceId = try reader.readString()
        serviceDescription = try reader.readString()
        serviceVersion = try reader.readString()
        mediaCapability = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(serviceId)
        parcel.appendOptionalString(serviceDescription)
        parcel.appendOptionalString(serviceVersion)
        parcel.append(mediaCapability)
    }
}
