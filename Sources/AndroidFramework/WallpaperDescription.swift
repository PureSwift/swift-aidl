import Binder

/// `android.app.wallpaper.WallpaperDescription`: one of the wallpapers a
/// wallpaper service can show, and how to present it to the user.
///
/// Matches `WallpaperDescription.writeToParcel` as of Android 16, which added
/// it.
public struct WallpaperDescription: BinderParcelable, Equatable, Sendable {

    /// The wallpaper service.
    public var component: ComponentName?

    /// Tells the service's wallpapers apart.
    public var id: String?

    public var thumbnail: Uri?
    public var title: CharSequence?

    /// Paragraphs about the wallpaper.
    public var description: [CharSequence] = []

    /// A page about the wallpaper, and what to call the link to it.
    public var contextUri: Uri?
    public var contextDescription: CharSequence?

    /// The service's own settings for the wallpaper.
    public var content = PersistableBundle()

    /// The part of the image to show for each `WallpaperManager.ORIENTATION_*`:
    /// portrait (`0`), landscape (`1`), square portrait (`2`) and square
    /// landscape (`3`). Others are not written.
    public var cropHints: [Int32: Rect] = [:]

    /// How much the image was scaled down when it was read.
    public var sampleSize: Float = 1

    public init(component: ComponentName? = nil, id: String? = nil) {
        self.component = component
        self.id = id
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(component: try reader.readComponentName(), id: try reader.readString8())
        thumbnail = try Self.readUri(from: &reader)
        title = try reader.readCharSequence()
        description = try reader.readArray { try $0.readCharSequence() }?.compactMap { $0 } ?? []
        contextUri = try Self.readUri(from: &reader)
        contextDescription = try reader.readCharSequence()
        content = try reader.readOptionalPersistableBundle() ?? PersistableBundle()
        for orientation in Self.orientations { cropHints[orientation] = try reader.readPresent(Rect.self) }
        sampleSize = try reader.readFloat()
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendComponentName(component)
        parcel.appendString8(id)
        try Self.writeUri(thumbnail, to: &parcel)
        try parcel.appendCharSequence(title)
        try parcel.appendCharSequenceArray(description)
        try Self.writeUri(contextUri, to: &parcel)
        try parcel.appendCharSequence(contextDescription)
        try content.write(to: &parcel)
        for orientation in Self.orientations { try parcel.appendPresent(cropHints[orientation]) }
        parcel.appendFloat(sampleSize)
    }

    private static let orientations: ClosedRange<Int32> = 0 ... 3

    /// `Uri.writeToParcel`, where type `0` is no URI.
    private static func writeUri(_ uri: Uri?, to parcel: inout Parcel) throws {
        guard let uri else {
            parcel.append(Int32(0))
            return
        }
        try uri.write(to: &parcel)
    }

    private static func readUri(from reader: inout Parcel.Reader) throws -> Uri? {
        var peek = reader
        guard try peek.readInt32() == 0 else { return try Uri(from: &reader) }
        reader = peek
        return nil
    }
}
