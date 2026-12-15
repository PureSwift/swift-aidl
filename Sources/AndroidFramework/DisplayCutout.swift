import Binder

/// `android.view.DisplayCutout`: the part of a display its content cannot use,
/// such as around a camera.
///
/// Matches `DisplayCutout.ParcelableWrapper` for ``AndroidRelease/current``,
/// which writes no cutout as `0` and null as `-1`:
///
/// | Release | Change |
/// |---|---|
/// | 11 | the safe insets, bounds and waterfall insets |
/// | 12 | the display size, density, specification, rotation and scale added |
/// | 13 | the physical display size and the size ratio added |
/// | 15 | ``sideOverrides`` added |
public struct DisplayCutout: Hashable, Sendable {

    /// Java's `NO_CUTOUT`: a display without a cutout.
    public static let noCutout = DisplayCutout()

    /// How far from each edge content is safe.
    public var safeInsets = Rect()

    /// The cutout's bounds on each side, empty where it has none.
    public var left = Rect()
    public var top = Rect()
    public var right = Rect()
    public var bottom = Rect()

    /// How far the display curves over each edge.
    public var waterfallInsets = Insets()

    /// Android 12 and later, as are ``displayHeight``, ``density``,
    /// ``specification``, ``rotation`` and ``scale``.
    public var displayWidth: Int32 = 0
    public var displayHeight: Int32 = 0

    /// Android 13 and later, as are ``physicalDisplayHeight`` and
    /// ``physicalPixelDisplaySizeRatio``.
    public var physicalDisplayWidth: Int32 = 0
    public var physicalDisplayHeight: Int32 = 0
    public var density: Float = 0

    /// The cutout's shape, as SVG path data.
    public var specification: String? = ""

    /// `Surface.ROTATION_*`.
    public var rotation: Int32 = 0
    public var scale: Float = 0
    public var physicalPixelDisplaySizeRatio: Float = 0

    /// The side each side's bounds count towards, or `-1` for its own.
    /// Android 15 added it.
    public var sideOverrides: [Int32]?

    public init() {}

    /// `ParcelableWrapper.readCutoutFromParcel`.
    static func read(from reader: inout Parcel.Reader) throws -> DisplayCutout? {
        switch try reader.readInt32() {
        case -1: nil
        case 0: noCutout
        default: try DisplayCutout(from: &reader)
        }
    }

    private init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        safeInsets = try reader.readPresent(Rect.self) ?? Rect()
        let bounds = try reader.readTypedArray(Rect.self, count: 4)
        left = bounds[0] ?? Rect()
        top = bounds[1] ?? Rect()
        right = bounds[2] ?? Rect()
        bottom = bounds[3] ?? Rect()
        waterfallInsets = try reader.readPresent(Insets.self) ?? Insets()
        guard release >= .android12 else { return }
        displayWidth = try reader.readInt32()
        displayHeight = try reader.readInt32()
        if release >= .android13 {
            physicalDisplayWidth = try reader.readInt32()
            physicalDisplayHeight = try reader.readInt32()
        }
        density = try reader.readFloat()
        specification = try reader.readString()
        rotation = try reader.readInt32()
        scale = try reader.readFloat()
        if release >= .android13 { physicalPixelDisplaySizeRatio = try reader.readFloat() }
        if release >= .android15 { sideOverrides = try reader.readInt32Array() }
    }

    /// `ParcelableWrapper.writeCutoutToParcel`.
    static func write(_ cutout: DisplayCutout?, to parcel: inout Parcel) throws {
        guard let cutout else {
            parcel.append(Int32(-1))
            return
        }
        guard cutout != noCutout else {
            parcel.append(Int32(0))
            return
        }
        parcel.append(Int32(1))
        try cutout.write(to: &parcel)
    }

    private func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        try parcel.appendPresent(safeInsets)
        try parcel.appendTypedArray([left, top, right, bottom])
        try parcel.appendPresent(waterfallInsets)
        guard release >= .android12 else { return }
        parcel.append(displayWidth)
        parcel.append(displayHeight)
        if release >= .android13 {
            parcel.append(physicalDisplayWidth)
            parcel.append(physicalDisplayHeight)
        }
        parcel.appendFloat(density)
        parcel.appendOptionalString(specification)
        parcel.append(rotation)
        parcel.appendFloat(scale)
        if release >= .android13 { parcel.appendFloat(physicalPixelDisplaySizeRatio) }
        if release >= .android15 { parcel.appendInt32Array(sideOverrides) }
    }
}
