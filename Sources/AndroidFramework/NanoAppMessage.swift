import Binder

/// `android.hardware.location.NanoAppMessage`: a message to or from a
/// nanoapp running on a context hub.
///
/// Matches `NanoAppMessage.writeToParcel` for ``AndroidRelease/current``:
/// the nanoapp id as an `int64`; whether the message is a broadcast, as an
/// `int32` that is set only when it is `1`; the message type; the body's
/// length, then the body as a byte array, whose own length must match;
/// then, from Android 15, whether delivery is reliable, the same way, and
/// the message sequence number.
public struct NanoAppMessage: BinderParcelable, Hashable, Sendable {

    public var nanoAppId: Int64
    public var isBroadcast: Bool
    public var messageType: Int32
    public var messageBody: [UInt8]

    /// Whether the message must be acknowledged. Not written before Android 15.
    public var isReliable: Bool

    /// The sequence number of a reliable message. Not written before Android 15.
    public var messageSequenceNumber: Int32

    public init(
        nanoAppId: Int64, isBroadcast: Bool = false, messageType: Int32, messageBody: [UInt8],
        isReliable: Bool = false, messageSequenceNumber: Int32 = 0
    ) {
        self.nanoAppId = nanoAppId
        self.isBroadcast = isBroadcast
        self.messageType = messageType
        self.messageBody = messageBody
        self.isReliable = isReliable
        self.messageSequenceNumber = messageSequenceNumber
    }

    public init(from reader: inout Parcel.Reader) throws {
        nanoAppId = try reader.readInt64()
        isBroadcast = try reader.readInt32() == 1
        messageType = try reader.readInt32()
        // `readByteArray` into an array of the size before it, which must match.
        let size = try reader.readInt32()
        guard let body = try reader.readBytes(), body.count == size else { throw ParcelError.invalidLength(size) }
        messageBody = body
        if AndroidRelease.current >= .android15 {
            isReliable = try reader.readInt32() == 1
            messageSequenceNumber = try reader.readInt32()
        } else {
            isReliable = false
            messageSequenceNumber = 0
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(nanoAppId)
        parcel.append(Int32(isBroadcast ? 1 : 0))
        parcel.append(messageType)
        parcel.append(Int32(messageBody.count))
        parcel.append(bytes: messageBody)
        if AndroidRelease.current >= .android15 {
            parcel.append(Int32(isReliable ? 1 : 0))
            parcel.append(messageSequenceNumber)
        }
    }
}
