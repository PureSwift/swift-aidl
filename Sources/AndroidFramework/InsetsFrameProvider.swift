import Binder

/// `android.view.InsetsFrameProvider`: an inset a window provides, such as a
/// navigation bar's. Android 14 is the first release here to send it.
///
/// Matches `InsetsFrameProvider.writeToParcel` for ``AndroidRelease/current``:
/// the ID, source and flags, the insets size, the per-window-type overrides,
/// the arbitrary rectangle and the minimal insets in the display cutout safe
/// area; Android 15 adds the bounding rectangles.
public struct InsetsFrameProvider: BinderParcelable, Hashable, Sendable {

    /// `InsetsFrameProvider.InsetsSizeOverride`: the insets size for one
    /// window type, written as the type then the size.
    public struct InsetsSizeOverride: BinderParcelable, Hashable, Sendable {

        /// `WindowManager.LayoutParams.TYPE_*`.
        public var windowType: Int32
        public var insetsSize: Insets?

        public init(windowType: Int32, insetsSize: Insets?) {
            self.windowType = windowType
            self.insetsSize = insetsSize
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(windowType: try reader.readInt32(), insetsSize: try reader.readPresent(Insets.self))
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(windowType)
            try parcel.appendPresent(insetsSize)
        }
    }

    /// The owner's hash, the index and the inset type, packed as Java packs
    /// them.
    public var id: Int32

    /// `SOURCE_*`.
    public var source: Int32 = 0

    /// `FLAG_*`.
    public var flags: Int32 = 0
    public var insetsSize: Insets?
    public var insetsSizeOverrides: [InsetsSizeOverride]?
    public var arbitraryRectangle: Rect?
    public var minimalInsetsSizeInDisplayCutoutSafe: Insets?

    /// Android 15 added it.
    public var boundingRects: [Rect]?

    public init(id: Int32, source: Int32 = 0, insetsSize: Insets? = nil) {
        self.id = id
        self.source = source
        self.insetsSize = insetsSize
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(id: try reader.readInt32(), source: try reader.readInt32())
        flags = try reader.readInt32()
        insetsSize = try reader.readPresent(Insets.self)
        insetsSizeOverrides = try reader.readTypedArray(InsetsSizeOverride.self)
        arbitraryRectangle = try reader.readPresent(Rect.self)
        minimalInsetsSizeInDisplayCutoutSafe = try reader.readPresent(Insets.self)
        if AndroidRelease.current >= .android15 { boundingRects = try reader.readTypedArray(Rect.self) }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(id)
        parcel.append(source)
        parcel.append(flags)
        try parcel.appendPresent(insetsSize)
        try parcel.appendTypedArray(insetsSizeOverrides)
        try parcel.appendPresent(arbitraryRectangle)
        try parcel.appendPresent(minimalInsetsSizeInDisplayCutoutSafe)
        if AndroidRelease.current >= .android15 { try parcel.appendTypedArray(boundingRects) }
    }
}
