import Binder

/// `android.app.WallpaperInfo`: a live wallpaper service and its metadata.
///
/// Matches `WallpaperInfo.writeToParcel` for ``AndroidRelease/current``:
/// the settings activity name as a string, the thumbnail, author,
/// description, context URI and context description resource ids as
/// `int32`s, whether to show metadata in the preview and whether it
/// supports ambient mode, the settings slice URI as a string, whether it
/// supports multiple displays, from Android 12L whether it uses the default
/// unfold transition, then the service as ``ResolveInfo`` writes it inline.
/// Each flag is an `int32`, set when it is not `0`.
public struct WallpaperInfo: BinderParcelable, Equatable, Sendable {

    public var settingsActivityName: String?
    public var thumbnailResource: Int32
    public var authorResource: Int32
    public var descriptionResource: Int32
    public var contextUriResource: Int32
    public var contextDescriptionResource: Int32
    public var showMetadataInPreview: Bool
    public var supportsAmbientMode: Bool
    public var settingsSliceUri: String?
    public var supportsMultipleDisplays: Bool

    /// Not written before Android 12L.
    public var shouldUseDefaultUnfoldTransition: Bool

    /// The wallpaper service.
    public var service: ResolveInfo

    public init(
        service: ResolveInfo, settingsActivityName: String? = nil, thumbnailResource: Int32 = -1,
        authorResource: Int32 = -1, descriptionResource: Int32 = -1, contextUriResource: Int32 = -1,
        contextDescriptionResource: Int32 = -1, showMetadataInPreview: Bool = false,
        supportsAmbientMode: Bool = false, settingsSliceUri: String? = nil, supportsMultipleDisplays: Bool = false,
        shouldUseDefaultUnfoldTransition: Bool = true
    ) {
        self.service = service
        self.settingsActivityName = settingsActivityName
        self.thumbnailResource = thumbnailResource
        self.authorResource = authorResource
        self.descriptionResource = descriptionResource
        self.contextUriResource = contextUriResource
        self.contextDescriptionResource = contextDescriptionResource
        self.showMetadataInPreview = showMetadataInPreview
        self.supportsAmbientMode = supportsAmbientMode
        self.settingsSliceUri = settingsSliceUri
        self.supportsMultipleDisplays = supportsMultipleDisplays
        self.shouldUseDefaultUnfoldTransition = shouldUseDefaultUnfoldTransition
    }

    public init(from reader: inout Parcel.Reader) throws {
        settingsActivityName = try reader.readString()
        thumbnailResource = try reader.readInt32()
        authorResource = try reader.readInt32()
        descriptionResource = try reader.readInt32()
        contextUriResource = try reader.readInt32()
        contextDescriptionResource = try reader.readInt32()
        showMetadataInPreview = try reader.readInt32() != 0
        supportsAmbientMode = try reader.readInt32() != 0
        settingsSliceUri = try reader.readString()
        supportsMultipleDisplays = try reader.readInt32() != 0
        shouldUseDefaultUnfoldTransition = AndroidRelease.current >= .android12L ? try reader.readInt32() != 0 : true
        service = try ResolveInfo(from: &reader)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(settingsActivityName)
        for resource in [
            thumbnailResource, authorResource, descriptionResource, contextUriResource, contextDescriptionResource,
        ] {
            parcel.append(resource)
        }
        parcel.append(Int32(showMetadataInPreview ? 1 : 0))
        parcel.append(Int32(supportsAmbientMode ? 1 : 0))
        parcel.appendOptionalString(settingsSliceUri)
        parcel.append(Int32(supportsMultipleDisplays ? 1 : 0))
        if AndroidRelease.current >= .android12L { parcel.append(Int32(shouldUseDefaultUnfoldTransition ? 1 : 0)) }
        try service.write(to: &parcel)
    }
}
