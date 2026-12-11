import Binder

/// `android.app.WallpaperColors`: the colors of a wallpaper, which the system
/// uses for theming.
///
/// Matches `WallpaperColors.writeToParcel` for ``AndroidRelease/current``:
///
/// | Android | Layout |
/// |---|---|
/// | 11 | the main colors as a count and ARGB `int32`s, then the hints |
/// | 12+ | the main colors, then every color with its population as a count and pairs of `int32`s, then the hints |
///
/// Java writes all colors in `HashMap` order; this type writes them sorted by
/// color, which a reader cannot tell apart.
public struct WallpaperColors: BinderParcelable, Hashable, Sendable {

    /// The most representative colors, as ARGB, most important first.
    public var mainColors: [Int32]

    /// Every color in the wallpaper, as ARGB, with how many pixels have it.
    /// Android 12 added it.
    public var allColors: [Int32: Int32]

    /// `HINT_*` flags, such as `HINT_SUPPORTS_DARK_TEXT` (`1`).
    public var colorHints: Int32

    public init(mainColors: [Int32] = [], allColors: [Int32: Int32] = [:], colorHints: Int32 = 0) {
        self.mainColors = mainColors
        self.allColors = allColors
        self.colorHints = colorHints
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        self.mainColors = try Self.readCount(&reader).map { _ in try reader.readInt32() }
        var allColors: [Int32: Int32] = [:]
        if release >= .android12 {
            for _ in try Self.readCount(&reader) {
                let color = try reader.readInt32()
                allColors[color] = try reader.readInt32()
            }
        }
        self.allColors = allColors
        self.colorHints = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Int32(mainColors.count))
        for color in mainColors { parcel.append(color) }
        if AndroidRelease.current >= .android12 {
            parcel.append(Int32(allColors.count))
            for (color, population) in allColors.sorted(by: { $0.key < $1.key }) {
                parcel.append(color)
                parcel.append(population)
            }
        }
        parcel.append(colorHints)
    }

    /// Java's loops read nothing for a count below one.
    private static func readCount(_ reader: inout Parcel.Reader) throws -> Range<Int32> {
        0..<max(try reader.readInt32(), 0)
    }
}
