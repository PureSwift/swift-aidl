import Binder

/// `android.bluetooth.BufferConstraints`: how much audio each A2DP codec can
/// buffer.
///
/// Matches `BufferConstraints.writeToParcel` from Android 12, which added it:
/// a `writeList`, or from Android 16 a `writeTypedList`.
public struct BufferConstraints: BinderParcelable, Hashable, Sendable {

    /// By `BluetoothCodecConfig.SOURCE_CODEC_TYPE_*`, up to 32.
    public var constraints: [BufferConstraint] = []

    public init(constraints: [BufferConstraint] = []) {
        self.constraints = constraints
    }

    public init(from reader: inout Parcel.Reader) throws {
        constraints = try AndroidRelease.current >= .android16
            ? reader.readTypedArray(BufferConstraint.self) ?? []
            : reader.readParcelableList(BufferConstraint.self) ?? []
    }

    public func write(to parcel: inout Parcel) throws {
        if AndroidRelease.current >= .android16 {
            try parcel.appendTypedArray(constraints)
        } else {
            try parcel.appendParcelableList(constraints)
        }
    }
}

/// `android.bluetooth.BufferConstraint`: how much audio a codec can buffer.
///
/// Matches `BufferConstraint.writeToParcel`, unchanged from Android 12, which
/// added it, through 16.
public struct BufferConstraint: BinderParcelable, Hashable, Sendable {

    public var defaultMillis: Int32
    public var maxMillis: Int32
    public var minMillis: Int32

    public init(defaultMillis: Int32, maxMillis: Int32, minMillis: Int32) {
        self.defaultMillis = defaultMillis
        self.maxMillis = maxMillis
        self.minMillis = minMillis
    }

    public init(from reader: inout Parcel.Reader) throws {
        defaultMillis = try reader.readInt32()
        maxMillis = try reader.readInt32()
        minMillis = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(defaultMillis)
        parcel.append(maxMillis)
        parcel.append(minMillis)
    }
}
