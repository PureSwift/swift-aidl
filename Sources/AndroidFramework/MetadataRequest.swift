import Binder

/// `android.service.settings.preferences.MetadataRequest`: asks for every
/// setting that an app shares. It has no fields.
///
/// Matches `MetadataRequest.writeToParcel` on Android 16, which added it.
public struct MetadataRequest: BinderParcelable, Hashable, Sendable {

    public init() {}

    public init(from reader: inout Parcel.Reader) throws {}

    public func write(to parcel: inout Parcel) throws {}
}
