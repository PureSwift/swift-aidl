import Binder

/// `android.view.KeyEvent`: a key press or release.
///
/// Matches `KeyEvent.writeToParcel`, unchanged from Android 11 through 16:
/// `InputEvent`'s key event token, `2`, then the event id, device id,
/// source and display id as `int32`s, the HMAC as a byte array, the action,
/// key code, repeat count, meta state, scan code and flags as `int32`s, the
/// down and event times as `int64`s, then the characters as a string.
/// Java's `KeyEvent` creator skips the token without checking it, and so
/// does reading here.
public struct KeyEvent: BinderParcelable, Hashable, Sendable {

    /// `InputEvent.PARCEL_TOKEN_KEY_EVENT`.
    static let parcelToken: Int32 = 2

    public var id: Int32
    public var deviceId: Int32
    public var source: Int32
    public var displayId: Int32

    /// The HMAC the input dispatcher signs verified events with.
    public var hmac: [UInt8]?

    public var action: Int32
    public var keyCode: Int32
    public var repeatCount: Int32
    public var metaState: Int32
    public var scanCode: Int32
    public var flags: Int32

    /// When the key went down, on the `SystemClock.uptimeMillis` clock: in
    /// nanoseconds from Android 13, in milliseconds before.
    public var downTime: Int64

    /// When this event happened, in the units of ``downTime``.
    public var eventTime: Int64

    /// The characters of an `ACTION_MULTIPLE` event.
    public var characters: String?

    public init(
        id: Int32 = 0, deviceId: Int32 = 0, source: Int32 = 0, displayId: Int32 = 0, hmac: [UInt8]? = nil,
        action: Int32, keyCode: Int32, repeatCount: Int32 = 0, metaState: Int32 = 0, scanCode: Int32 = 0,
        flags: Int32 = 0, downTime: Int64 = 0, eventTime: Int64 = 0, characters: String? = nil
    ) {
        self.id = id
        self.deviceId = deviceId
        self.source = source
        self.displayId = displayId
        self.hmac = hmac
        self.action = action
        self.keyCode = keyCode
        self.repeatCount = repeatCount
        self.metaState = metaState
        self.scanCode = scanCode
        self.flags = flags
        self.downTime = downTime
        self.eventTime = eventTime
        self.characters = characters
    }

    public init(from reader: inout Parcel.Reader) throws {
        _ = try reader.readInt32()
        self.id = try reader.readInt32()
        self.deviceId = try reader.readInt32()
        self.source = try reader.readInt32()
        self.displayId = try reader.readInt32()
        self.hmac = try reader.readBytes()
        self.action = try reader.readInt32()
        self.keyCode = try reader.readInt32()
        self.repeatCount = try reader.readInt32()
        self.metaState = try reader.readInt32()
        self.scanCode = try reader.readInt32()
        self.flags = try reader.readInt32()
        self.downTime = try reader.readInt64()
        self.eventTime = try reader.readInt64()
        self.characters = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(Self.parcelToken)
        parcel.append(id)
        parcel.append(deviceId)
        parcel.append(source)
        parcel.append(displayId)
        if let hmac { parcel.append(bytes: hmac) } else { parcel.appendNullBytes() }
        parcel.append(action)
        parcel.append(keyCode)
        parcel.append(repeatCount)
        parcel.append(metaState)
        parcel.append(scanCode)
        parcel.append(flags)
        parcel.append(downTime)
        parcel.append(eventTime)
        parcel.appendOptionalString(characters)
    }
}
