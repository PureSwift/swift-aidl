import Binder

/// `android.app.AsyncNotedAppOp`: a use of private data that the system noted
/// on an app's behalf, told to the app afterwards.
///
/// Matches `AsyncNotedAppOp.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct AsyncNotedAppOp: BinderParcelable, Hashable, Sendable {

    /// `AppOpsManager.OP_*`.
    public var opCode: Int32

    /// The UID that noted it.
    public var notingUid: Int32

    /// The part of the app it was noted for.
    public var attributionTag: String?

    /// Set by whoever noted it. Java does not allow nil.
    public var message: String?

    /// Wall-clock milliseconds.
    public var time: Int64

    public init(opCode: Int32, notingUid: Int32, attributionTag: String? = nil, message: String?, time: Int64) {
        self.opCode = opCode
        self.notingUid = notingUid
        self.attributionTag = attributionTag
        self.message = message
        self.time = time
    }

    /// Set in the leading flags when there is an attribution tag.
    private static let hasAttributionTag: Int32 = 0x4

    public init(from reader: inout Parcel.Reader) throws {
        let fields = try reader.readInt32()
        opCode = try reader.readInt32()
        notingUid = try reader.readInt32()
        attributionTag = fields & Self.hasAttributionTag != 0 ? try reader.readString() : nil
        message = try reader.readString()
        time = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(attributionTag == nil ? 0 : Self.hasAttributionTag)
        parcel.append(opCode)
        parcel.append(notingUid)
        if let attributionTag { parcel.append(attributionTag) }
        if let message { parcel.append(message) } else { parcel.appendNullString() }
        parcel.append(time)
    }
}
