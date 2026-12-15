import Binder

/// `android.view.VerifiedInputEvent`: the parts of an ``InputEvent`` that the
/// system confirms it sent.
///
/// Matches `VerifiedInputEvent.writeToParcel` and those of `VerifiedKeyEvent`
/// and `VerifiedMotionEvent`, unchanged from Android 11 through 16: the kind
/// of event, `1` for a key and `2` for motion, the fields they share, then the
/// ``details``.
public struct VerifiedInputEvent: BinderParcelable, Hashable, Sendable {

    /// What `VerifiedKeyEvent` adds.
    public struct Key: Hashable, Sendable {

        /// `KeyEvent.ACTION_DOWN` or `ACTION_UP`.
        public var action: Int32
        public var downTimeNanos: Int64 = 0
        public var flags: Int32 = 0
        public var keyCode: Int32
        public var scanCode: Int32 = 0
        public var metaState: Int32 = 0
        public var repeatCount: Int32 = 0

        public init(action: Int32, keyCode: Int32) {
            self.action = action
            self.keyCode = keyCode
        }
    }

    /// What `VerifiedMotionEvent` adds.
    public struct Motion: Hashable, Sendable {

        public var rawX: Float
        public var rawY: Float

        /// `MotionEvent.ACTION_*`, without a pointer index.
        public var actionMasked: Int32
        public var downTimeNanos: Int64 = 0
        public var flags: Int32 = 0
        public var metaState: Int32 = 0
        public var buttonState: Int32 = 0

        public init(actionMasked: Int32, rawX: Float, rawY: Float) {
            self.actionMasked = actionMasked
            self.rawX = rawX
            self.rawY = rawY
        }
    }

    public enum Details: Hashable, Sendable {
        case key(Key)
        case motion(Motion)
    }

    public var deviceId: Int32 = 0
    public var eventTimeNanos: Int64 = 0

    /// `InputDevice.SOURCE_*`.
    public var source: Int32 = 0
    public var displayId: Int32 = 0
    public var details: Details

    public init(_ details: Details) {
        self.details = details
    }

    public init(from reader: inout Parcel.Reader) throws {
        let type = try reader.readInt32()
        guard type == 1 || type == 2 else { throw ParcelError.invalidLength(type) }
        deviceId = try reader.readInt32()
        eventTimeNanos = try reader.readInt64()
        source = try reader.readInt32()
        displayId = try reader.readInt32()
        if type == 1 {
            let action = try reader.readInt32(), downTime = try reader.readInt64(), flags = try reader.readInt32()
            var key = Key(action: action, keyCode: try reader.readInt32())
            key.downTimeNanos = downTime
            key.flags = flags
            key.scanCode = try reader.readInt32()
            key.metaState = try reader.readInt32()
            key.repeatCount = try reader.readInt32()
            details = .key(key)
        } else {
            let x = try reader.readFloat(), y = try reader.readFloat()
            var motion = Motion(actionMasked: try reader.readInt32(), rawX: x, rawY: y)
            motion.downTimeNanos = try reader.readInt64()
            motion.flags = try reader.readInt32()
            motion.metaState = try reader.readInt32()
            motion.buttonState = try reader.readInt32()
            details = .motion(motion)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        switch details {
        case .key: parcel.append(Int32(1))
        case .motion: parcel.append(Int32(2))
        }
        parcel.append(deviceId)
        parcel.append(eventTimeNanos)
        parcel.append(source)
        parcel.append(displayId)
        switch details {
        case let .key(key):
            parcel.append(key.action)
            parcel.append(key.downTimeNanos)
            parcel.append(key.flags)
            parcel.append(key.keyCode)
            parcel.append(key.scanCode)
            parcel.append(key.metaState)
            parcel.append(key.repeatCount)
        case let .motion(motion):
            parcel.appendFloat(motion.rawX)
            parcel.appendFloat(motion.rawY)
            parcel.append(motion.actionMasked)
            parcel.append(motion.downTimeNanos)
            parcel.append(motion.flags)
            parcel.append(motion.metaState)
            parcel.append(motion.buttonState)
        }
    }
}
