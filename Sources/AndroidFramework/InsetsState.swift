import Binder

/// `android.view.PrivacyIndicatorBounds`: where the microphone and camera
/// indicator is in each rotation.
///
/// Matches `PrivacyIndicatorBounds.writeToParcel`, unchanged from Android 12,
/// which added it, through 16: the bounds, then the rotation.
public struct PrivacyIndicatorBounds: BinderParcelable, Hashable, Sendable {

    /// The bounds in each `Surface.ROTATION_*`, `nil` where they are not known.
    public var staticBounds: [Rect?]

    /// `Surface.ROTATION_*`.
    public var rotation: Int32

    public init(staticBounds: [Rect?] = [nil, nil, nil, nil], rotation: Int32 = 0) {
        self.staticBounds = staticBounds
        self.rotation = rotation
    }

    /// Java refuses null bounds, as this does.
    public init(from reader: inout Parcel.Reader) throws {
        guard let staticBounds = try reader.readSparselyTypedArray(Rect.self) else { throw ParcelError.invalidLength(-1) }
        self.init(staticBounds: staticBounds, rotation: try reader.readInt32())
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendSparselyTypedArray(staticBounds)
        parcel.append(rotation)
    }
}

/// `android.view.InsetsState`: everything that covers the edges of a display.
///
/// Matches `InsetsState.writeToParcel` for ``AndroidRelease/current``:
///
/// | Release | Change |
/// |---|---|
/// | 11 | the display frame and sources, both by Java class name |
/// | 12 | written directly; the cutout, rounded corners and privacy indicator added |
/// | 13 | ``roundedCornerFrame`` added after the corners |
/// | 14 | the sources moved to the end, after the new ``displayShape`` |
/// | 16 | ``sequence`` added before the sources |
public struct InsetsState: BinderParcelable, Hashable, Sendable {

    /// The display's bounds, which the sources are relative to.
    public var displayFrame = Rect()

    /// Android 12 and later.
    public var displayCutout: DisplayCutout? = .noCutout

    /// Android 12 and later.
    public var roundedCorners: RoundedCorners? = .noRoundedCorners

    /// What the rounded corners are relative to. Android 13 and later.
    public var roundedCornerFrame = Rect()

    /// Android 12 and later.
    public var privacyIndicatorBounds: PrivacyIndicatorBounds? = PrivacyIndicatorBounds()

    /// Android 14 and later.
    public var displayShape: DisplayShape? = DisplayShape()

    /// Counts the changes, so that old states can be told from new ones.
    /// Android 16 added it.
    public var sequence: Int32 = .min

    /// Through Android 13 there is at most one of each type, and they are
    /// read in order of type.
    public var sources: [InsetsSource]

    public init(displayFrame: Rect = Rect(), sources: [InsetsSource] = []) {
        self.displayFrame = displayFrame
        self.sources = sources
    }

    /// The number of `ITYPE_*` types, which is the length of Java's array of
    /// sources through Android 13.
    private static func typeCount(_ release: AndroidRelease) -> Int {
        switch release {
        case .android11: 16
        case .android12, .android12L: 22
        default: 24
        }
    }

    /// ``InsetsState`` has a source the release has no place for: through
    /// Android 13, one whose type is not an `ITYPE_*` or is there already.
    public struct SourceTypeError: Error, Equatable, Sendable {
        public var type: Int32
    }

    /// The sources in their places in Java's array, through Android 13.
    private func sourcesByType(_ release: AndroidRelease) throws -> [InsetsSource?] {
        var places = [InsetsSource?](repeating: nil, count: Self.typeCount(release))
        for source in sources {
            guard places.indices.contains(Int(source.type)), places[Int(source.type)] == nil else {
                throw SourceTypeError(type: source.type)
            }
            places[Int(source.type)] = source
        }
        return places
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        guard release >= .android12 else {
            self.init(
                displayFrame: try reader.readParcelable(Rect.self) ?? Rect(),
                sources: try reader.readParcelableArray(InsetsSource.self) ?? []
            )
            return
        }
        self.init(displayFrame: try Rect(from: &reader))
        displayCutout = try DisplayCutout.read(from: &reader)
        if release < .android14 {
            sources = try reader.readTypedArray(InsetsSource.self, count: Self.typeCount(release)).compactMap { $0 }
        }
        roundedCorners = try reader.readPresent(RoundedCorners.self)
        if release >= .android13 { roundedCornerFrame = try Rect(from: &reader) }
        privacyIndicatorBounds = try reader.readPresent(PrivacyIndicatorBounds.self)
        guard release >= .android14 else { return }
        displayShape = try reader.readPresent(DisplayShape.self)
        if release >= .android16 { sequence = try reader.readInt32() }
        sources = try reader.readTypedArray(InsetsSource.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        guard release >= .android12 else {
            try parcel.appendParcelable(displayFrame)
            let places = try sourcesByType(release)
            parcel.append(Int32(places.count))
            for source in places { try parcel.appendParcelable(source) }
            return
        }
        try displayFrame.write(to: &parcel)
        try DisplayCutout.write(displayCutout, to: &parcel)
        if release < .android14 { try parcel.appendSparselyTypedArray(sourcesByType(release)) }
        try parcel.appendPresent(roundedCorners)
        if release >= .android13 { try roundedCornerFrame.write(to: &parcel) }
        try parcel.appendPresent(privacyIndicatorBounds)
        guard release >= .android14 else { return }
        try parcel.appendPresent(displayShape)
        if release >= .android16 { parcel.append(sequence) }
        try parcel.appendTypedArray(sources)
    }
}
