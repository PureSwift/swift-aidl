import Binder

/// `android.hardware.location.ContextHubMessage`: a message to or from a
/// context hub, in the API that ``NanoAppMessage`` replaced.
///
/// Matches `ContextHubMessage.writeToParcel`, unchanged from Android 11
/// through 16: the type and version as `int32`s, the data's length, then
/// the data as a byte array, whose own length must match.
public struct ContextHubMessage: BinderParcelable, Hashable, Sendable {

    public var messageType: Int32
    public var version: Int32
    public var data: [UInt8]

    public init(messageType: Int32, version: Int32, data: [UInt8]) {
        self.messageType = messageType
        self.version = version
        self.data = data
    }

    public init(from reader: inout Parcel.Reader) throws {
        messageType = try reader.readInt32()
        version = try reader.readInt32()
        // `readByteArray` into an array of the size before it, which must match.
        let size = try reader.readInt32()
        guard let data = try reader.readBytes(), data.count == size else { throw ParcelError.invalidLength(size) }
        self.data = data
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(messageType)
        parcel.append(version)
        parcel.append(Int32(data.count))
        parcel.append(bytes: data)
    }
}
