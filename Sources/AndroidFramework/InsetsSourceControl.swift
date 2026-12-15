import Binder

/// `android.view.InsetsSourceControl`: lets a window move one insets source,
/// such as to animate the input method.
///
/// Matches `InsetsSourceControl.writeToParcel` for
/// ``AndroidRelease/current``:
///
/// | Release | Change |
/// |---|---|
/// | 11 | the type, and the leash and position by Java class name |
/// | 12 | written directly; ``insetsHint`` and ``skipsAnimationOnce`` added at the end |
/// | 14 | ``id`` added before the type, and ``isInitiallyVisible`` after the leash |
/// | 16 | ``imeStatsToken`` added at the end |
public struct InsetsSourceControl: BinderParcelable, Hashable, Sendable {

    /// `InsetsSourceControl.Array`: controls sent together. Android 14 added
    /// it.
    ///
    /// Matches `Array.writeToParcel`: the controls; Android 16 adds the
    /// sequence number.
    public struct Array: BinderParcelable, Hashable, Sendable {

        public var controls: [InsetsSourceControl]?

        /// Counts the changes, so that old controls can be told from new ones.
        /// Android 16 added it.
        public var sequence: Int32 = .min

        public init(_ controls: [InsetsSourceControl]?) {
            self.controls = controls
        }

        public init(from reader: inout Parcel.Reader) throws {
            controls = try reader.readTypedArray(InsetsSourceControl.self)
            if AndroidRelease.current >= .android16 { sequence = try reader.readInt32() }
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendTypedArray(controls)
            if AndroidRelease.current >= .android16 { parcel.append(sequence) }
        }
    }

    /// The ID of the ``InsetsSource``. Android 14 added it.
    public var id: Int32 = 0

    /// The type of the ``InsetsSource``, which Android 14 changed.
    public var type: Int32

    /// Moves the source, or `nil` when it cannot be animated.
    public var leash: SurfaceControl?

    /// Android 14 and later.
    public var isInitiallyVisible = false
    public var surfacePosition: Point?

    /// The insets the source gives. Android 12 and later.
    public var insetsHint: Insets? = Insets()

    /// Android 12 and later.
    public var skipsAnimationOnce = false

    /// The input method request being tracked. Android 16 added it.
    public var imeStatsToken: ImeTracker.Token?

    public init(id: Int32 = 0, type: Int32, leash: SurfaceControl?, surfacePosition: Point? = Point()) {
        self.id = id
        self.type = type
        self.leash = leash
        self.surfacePosition = surfacePosition
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        guard release >= .android12 else {
            type = try reader.readInt32()
            leash = try reader.readParcelable(SurfaceControl.self)
            surfacePosition = try reader.readParcelable(Point.self)
            return
        }
        if release >= .android14 { id = try reader.readInt32() }
        type = try reader.readInt32()
        leash = try reader.readPresent(SurfaceControl.self)
        if release >= .android14 { isInitiallyVisible = try reader.readBool() }
        surfacePosition = try reader.readPresent(Point.self)
        insetsHint = try reader.readPresent(Insets.self)
        skipsAnimationOnce = try reader.readBool()
        if release >= .android16 { imeStatsToken = try reader.readPresent(ImeTracker.Token.self) }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        guard release >= .android12 else {
            parcel.append(type)
            try parcel.appendParcelable(leash)
            try parcel.appendParcelable(surfacePosition)
            return
        }
        if release >= .android14 { parcel.append(id) }
        parcel.append(type)
        try parcel.appendPresent(leash)
        if release >= .android14 { parcel.append(isInitiallyVisible) }
        try parcel.appendPresent(surfacePosition)
        try parcel.appendPresent(insetsHint)
        parcel.append(skipsAnimationOnce)
        if release >= .android16 { try parcel.appendPresent(imeStatsToken) }
    }
}
