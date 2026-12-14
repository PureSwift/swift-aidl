import Binder

/// `android.hardware.contexthub.HubMessage`: a message between endpoints on
/// context hubs. Added in Android 16.
///
/// Matches `HubMessage.writeToParcel` in Android 16: the message type as an
/// `int32`; the body's length, then the body as a byte array, whose own
/// length must match; whether a response is required, as an `int32` that is
/// set only when it is `1`; then the sequence number as an `int32`.
public struct HubMessage: BinderParcelable, Hashable, Sendable {

    public var messageType: Int32
    public var messageBody: [UInt8]
    public var isResponseRequired: Bool
    public var messageSequenceNumber: Int32

    public init(
        messageType: Int32, messageBody: [UInt8], isResponseRequired: Bool = false, messageSequenceNumber: Int32 = 0
    ) {
        self.messageType = messageType
        self.messageBody = messageBody
        self.isResponseRequired = isResponseRequired
        self.messageSequenceNumber = messageSequenceNumber
    }

    public init(from reader: inout Parcel.Reader) throws {
        messageType = try reader.readInt32()
        // `readByteArray` into an array of the size before it, which must match.
        let size = try reader.readInt32()
        guard let body = try reader.readBytes(), body.count == size else { throw ParcelError.invalidLength(size) }
        messageBody = body
        isResponseRequired = try reader.readInt32() == 1
        messageSequenceNumber = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(messageType)
        parcel.append(Int32(messageBody.count))
        parcel.append(bytes: messageBody)
        parcel.append(Int32(isResponseRequired ? 1 : 0))
        parcel.append(messageSequenceNumber)
    }
}
