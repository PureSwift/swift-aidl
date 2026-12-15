import Binder

/// `com.android.ims.internal.uce.common.UceLong`: a number that an IMS User
/// Capability Exchange (UCE) service returns through an `inout` argument.
///
/// Matches `UceLong.writeToParcel`, unchanged from Android 11 through 16: the
/// value as an `int64`, then the client id as an `int32`.
public struct UceLong: BinderParcelable, Hashable, Sendable {

    public var uceLong: Int64
    public var clientId: Int32

    public init(uceLong: Int64 = 0, clientId: Int32 = 1001) {
        self.uceLong = uceLong
        self.clientId = clientId
    }

    public init(from reader: inout Parcel.Reader) throws {
        uceLong = try reader.readInt64()
        clientId = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(uceLong)
        parcel.append(clientId)
    }
}
