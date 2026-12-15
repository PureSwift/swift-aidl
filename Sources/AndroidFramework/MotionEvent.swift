import Binder

/// `android.view.MotionEvent`: movement of a finger, mouse, stylus or other
/// pointer.
///
/// Matches `MotionEvent.writeToParcel` and the native
/// `MotionEvent::writeToParcel` for ``AndroidRelease/current``: `InputEvent`'s
/// motion event token, `1`, then the number of pointers and of samples, the
/// fields, each pointer's properties, and each sample's time and coordinates.
///
/// | Release | Change |
/// |---|---|
/// | 11 | a scale and an offset for ``transform`` |
/// | 12 | the whole of ``transform``; ``displayWidth`` and ``displayHeight`` added |
/// | 12L | ``displayOrientation`` added |
/// | 13 | ``rawTransform`` in place of the display's orientation and size |
/// | 14 | ``PointerCoords/isResampled`` added |
///
/// Java's `MotionEvent` creator skips the token without checking it, and so
/// does reading here.
public struct MotionEvent: BinderParcelable, Hashable, Sendable {

    /// `InputEvent.PARCEL_TOKEN_MOTION_EVENT`.
    static let parcelToken: Int32 = 1

    /// The native `MAX_POINTERS`.
    public static let maximumPointerCount = 16

    /// The native `MAX_SAMPLES`.
    public static let maximumSampleCount = 65_535

    /// The native `ui::Transform`, which maps the coordinates on the wire to
    /// another space: `x' = scaleX * x + skewX * y + translationX`, and
    /// `y' = skewY * x + scaleY * y + translationY`.
    public struct Transform: Hashable, Sendable {

        public var scaleX: Float = 1
        public var skewX: Float = 0
        public var translationX: Float = 0
        public var skewY: Float = 0
        public var scaleY: Float = 1
        public var translationY: Float = 0

        /// Leaves coordinates as they are.
        public init() {}

        public init(
            scaleX: Float = 1, skewX: Float = 0, translationX: Float = 0,
            skewY: Float = 0, scaleY: Float = 1, translationY: Float = 0
        ) {
            self.scaleX = scaleX
            self.skewX = skewX
            self.translationX = translationX
            self.skewY = skewY
            self.scaleY = scaleY
            self.translationY = translationY
        }

        init(from reader: inout Parcel.Reader) throws {
            scaleX = try reader.readFloat()
            skewX = try reader.readFloat()
            translationX = try reader.readFloat()
            skewY = try reader.readFloat()
            scaleY = try reader.readFloat()
            translationY = try reader.readFloat()
        }

        func write(to parcel: inout Parcel) {
            for value in [scaleX, skewX, translationX, skewY, scaleY, translationY] { parcel.appendFloat(value) }
        }
    }

    /// `MotionEvent.PointerProperties`.
    public struct PointerProperties: Hashable, Sendable {

        /// Stays the same while the pointer is down.
        public var id: Int32

        /// `MotionEvent.TOOL_TYPE_*`.
        public var toolType: Int32

        public init(id: Int32, toolType: Int32 = 0) {
            self.id = id
            self.toolType = toolType
        }
    }

    /// `MotionEvent.PointerCoords`: where a pointer is, before ``transform``.
    public struct PointerCoords: Hashable, Sendable {

        /// The native `MAX_AXES`.
        public static let maximumAxisCount = 30

        /// Each `MotionEvent.AXIS_*`, from 0 to 63, that has a value. The
        /// others are zero.
        public var axes: [Int32: Float]

        /// Whether the coordinates were computed between two samples. Android
        /// 14 and later.
        public var isResampled: Bool

        public init(axes: [Int32: Float] = [:], isResampled: Bool = false) {
            self.axes = axes
            self.isResampled = isResampled
        }

        public init(x: Float, y: Float) {
            self.init(axes: [0: x, 1: y])
        }

        /// `AXIS_X`.
        public var x: Float {
            get { axes[0, default: 0] }
            set { axes[0] = newValue }
        }

        /// `AXIS_Y`.
        public var y: Float {
            get { axes[1, default: 0] }
            set { axes[1] = newValue }
        }

        init(from reader: inout Parcel.Reader) throws {
            // Axis 0 is the highest bit.
            let bits = UInt64(bitPattern: try reader.readInt64())
            guard bits.nonzeroBitCount <= Self.maximumAxisCount else {
                throw ParcelError.invalidLength(Int32(bits.nonzeroBitCount))
            }
            axes = [:]
            for axis in 0 ..< Int32(64) where bits & (1 << 63) >> UInt64(axis) != 0 {
                axes[axis] = try reader.readFloat()
            }
            isResampled = AndroidRelease.current >= .android14 ? try reader.readBool() : false
        }

        func write(to parcel: inout Parcel) throws {
            let sorted = axes.sorted { $0.key < $1.key }
            guard sorted.count <= Self.maximumAxisCount, sorted.allSatisfy({ (0 ..< 64).contains($0.key) }) else {
                throw LayoutError.axes
            }
            parcel.append(Int64(bitPattern: sorted.reduce(UInt64(0)) { $0 | (1 << 63) >> UInt64($1.key) }))
            for (_, value) in sorted { parcel.appendFloat(value) }
            if AndroidRelease.current >= .android14 { parcel.append(isResampled) }
        }
    }

    /// Where every pointer was at one time.
    public struct Sample: Hashable, Sendable {

        /// On the `SystemClock.uptimeMillis` clock, in nanoseconds.
        public var eventTime: Int64

        /// One for each of ``MotionEvent/pointers``, in the same order.
        public var coordinates: [PointerCoords]

        public init(eventTime: Int64, coordinates: [PointerCoords]) {
            self.eventTime = eventTime
            self.coordinates = coordinates
        }
    }

    /// The event cannot be written, since Android would refuse or misread it.
    public enum LayoutError: Error, Equatable, Sendable {
        /// There are no pointers, or over ``MotionEvent/maximumPointerCount``.
        case pointerCount(Int)
        /// There are no samples, or over ``MotionEvent/maximumSampleCount``.
        case sampleCount(Int)
        /// A sample has more or fewer coordinates than the event has pointers.
        case coordinateCount(Int)
        /// ``MotionEvent/hmac`` is not 32 bytes.
        case hmacSize(Int)
        /// An axis is not from 0 to 63, or there are too many.
        case axes
    }

    public var id: Int32 = 0
    public var deviceId: Int32 = 0

    /// `InputDevice.SOURCE_*`.
    public var source: Int32 = 0
    public var displayId: Int32 = 0

    /// The 32-byte HMAC the input dispatcher signs verified events with; zeros
    /// for other events.
    public var hmac = [UInt8](repeating: 0, count: 32)

    /// `ACTION_*`, with the index of the pointer it is about in the second byte.
    public var action: Int32

    /// `BUTTON_*`, for a button press or release.
    public var actionButton: Int32 = 0

    /// `FLAG_*`.
    public var flags: Int32 = 0

    /// `EDGE_*`.
    public var edgeFlags: Int32 = 0

    /// `KeyEvent.META_*`.
    public var metaState: Int32 = 0

    /// Every `BUTTON_*` that is down.
    public var buttonState: Int32 = 0

    /// `CLASSIFICATION_*`.
    public var classification: Int8 = 0

    /// Maps the coordinates to the window's. Android 11 has only the scale and
    /// translation.
    public var transform = Transform()

    public var xPrecision: Float = 1
    public var yPrecision: Float = 1

    /// Where the mouse cursor was, before ``transform``; `nil`, which is NaN on
    /// the wire, for an event that is not from a mouse.
    public var rawXCursorPosition: Float?
    public var rawYCursorPosition: Float?

    /// `ui::Transform::RotationFlags`. Android 12L only.
    public var displayOrientation: UInt32 = 0

    /// Android 12 and 12L only.
    public var displayWidth: Int32 = 0

    /// Android 12 and 12L only.
    public var displayHeight: Int32 = 0

    /// Maps the coordinates to what `getRawX` and `getRawY` return. Android 13
    /// and later.
    public var rawTransform = Transform()

    /// When the gesture started, on the `SystemClock.uptimeMillis` clock, in
    /// nanoseconds.
    public var downTime: Int64 = 0

    public var pointers: [PointerProperties]

    /// The samples since the last event, oldest first. The last is the current
    /// position, and the ones before it are Java's history.
    public var samples: [Sample]

    public init(action: Int32, pointers: [PointerProperties], samples: [Sample]) {
        self.action = action
        self.pointers = pointers
        self.samples = samples
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        _ = try reader.readInt32()
        let pointerCount = try reader.readInt32()
        guard (1 ... Self.maximumPointerCount).contains(Int(pointerCount)) else {
            throw ParcelError.invalidLength(pointerCount)
        }
        let sampleCount = try reader.readInt32()
        guard (1 ... Self.maximumSampleCount).contains(Int(sampleCount)) else {
            throw ParcelError.invalidLength(sampleCount)
        }
        id = try reader.readInt32()
        deviceId = try reader.readInt32()
        source = try reader.readInt32()
        displayId = try reader.readInt32()
        guard let hmac = try reader.readBytes(), hmac.count == 32 else { throw ParcelError.invalidLength(-1) }
        self.hmac = hmac
        action = try reader.readInt32()
        actionButton = try reader.readInt32()
        flags = try reader.readInt32()
        edgeFlags = try reader.readInt32()
        metaState = try reader.readInt32()
        buttonState = try reader.readInt32()
        classification = try reader.readByte()
        if release >= .android12 {
            transform = try Transform(from: &reader)
        } else {
            transform.scaleX = try reader.readFloat()
            transform.scaleY = try reader.readFloat()
            transform.translationX = try reader.readFloat()
            transform.translationY = try reader.readFloat()
        }
        xPrecision = try reader.readFloat()
        yPrecision = try reader.readFloat()
        let cursor = (x: try reader.readFloat(), y: try reader.readFloat())
        rawXCursorPosition = cursor.x.isNaN ? nil : cursor.x
        rawYCursorPosition = cursor.y.isNaN ? nil : cursor.y
        if release >= .android13 {
            rawTransform = try Transform(from: &reader)
        } else if release >= .android12 {
            if release == .android12L { displayOrientation = UInt32(bitPattern: try reader.readInt32()) }
            displayWidth = try reader.readInt32()
            displayHeight = try reader.readInt32()
        }
        downTime = try reader.readInt64()
        // Grown one element at a time: a short parcel runs out first.
        pointers = []
        for _ in 0 ..< pointerCount {
            pointers.append(PointerProperties(id: try reader.readInt32(), toolType: try reader.readInt32()))
        }
        samples = []
        for _ in 0 ..< sampleCount {
            var sample = Sample(eventTime: try reader.readInt64(), coordinates: [])
            for _ in 0 ..< pointerCount { sample.coordinates.append(try PointerCoords(from: &reader)) }
            samples.append(sample)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        guard (1 ... Self.maximumPointerCount).contains(pointers.count) else {
            throw LayoutError.pointerCount(pointers.count)
        }
        guard (1 ... Self.maximumSampleCount).contains(samples.count) else {
            throw LayoutError.sampleCount(samples.count)
        }
        guard hmac.count == 32 else { throw LayoutError.hmacSize(hmac.count) }
        let release = AndroidRelease.current
        parcel.append(Self.parcelToken)
        parcel.append(Int32(pointers.count))
        parcel.append(Int32(samples.count))
        parcel.append(id)
        parcel.append(deviceId)
        parcel.append(source)
        parcel.append(displayId)
        parcel.append(bytes: hmac)
        parcel.append(action)
        parcel.append(actionButton)
        parcel.append(flags)
        parcel.append(edgeFlags)
        parcel.append(metaState)
        parcel.append(buttonState)
        parcel.append(byte: classification)
        if release >= .android12 {
            transform.write(to: &parcel)
        } else {
            parcel.appendFloat(transform.scaleX)
            parcel.appendFloat(transform.scaleY)
            parcel.appendFloat(transform.translationX)
            parcel.appendFloat(transform.translationY)
        }
        parcel.appendFloat(xPrecision)
        parcel.appendFloat(yPrecision)
        parcel.appendFloat(rawXCursorPosition ?? .nan)
        parcel.appendFloat(rawYCursorPosition ?? .nan)
        if release >= .android13 {
            rawTransform.write(to: &parcel)
        } else if release >= .android12 {
            if release == .android12L { parcel.append(Int32(bitPattern: displayOrientation)) }
            parcel.append(displayWidth)
            parcel.append(displayHeight)
        }
        parcel.append(downTime)
        for pointer in pointers {
            parcel.append(pointer.id)
            parcel.append(pointer.toolType)
        }
        for sample in samples {
            guard sample.coordinates.count == pointers.count else {
                throw LayoutError.coordinateCount(sample.coordinates.count)
            }
            parcel.append(sample.eventTime)
            for coordinates in sample.coordinates { try coordinates.write(to: &parcel) }
        }
    }
}
