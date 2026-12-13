import Binder

/// `com.android.internal.widget.VerifyCredentialResponse`: the result of
/// checking a lock screen credential.
///
/// Matches `VerifyCredentialResponse.writeToParcel` for
/// ``AndroidRelease/current``:
///
/// - **Android 12 to 16:** the response code, the retry timeout, the
///   Gatekeeper auth token as a byte array, then the Gatekeeper password
///   handle as an `int64`.
/// - **Android 11:** the response code, then for ``ResponseCode/retry`` the
///   timeout, or for ``ResponseCode/ok`` the payload's length followed by the
///   payload as a byte array (just `0` when there is none). The payload is
///   the auth token; the timeout and handle of other responses are not sent.
public struct VerifyCredentialResponse: BinderParcelable, Hashable, Sendable {

    /// `RESPONSE_*`.
    public struct ResponseCode: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        public static let error = Self(rawValue: -1)
        public static let ok = Self(rawValue: 0)
        public static let retry = Self(rawValue: 1)
    }

    public var responseCode: ResponseCode

    /// How long to wait before trying again, in milliseconds.
    public var timeout: Int32

    /// The Gatekeeper hardware auth token.
    public var gatekeeperHAT: [UInt8]?

    /// The handle to the Gatekeeper password. Not sent before Android 12.
    public var gatekeeperPasswordHandle: Int64

    public init(
        responseCode: ResponseCode, timeout: Int32 = 0, gatekeeperHAT: [UInt8]? = nil, gatekeeperPasswordHandle: Int64 = 0
    ) {
        self.responseCode = responseCode
        self.timeout = timeout
        self.gatekeeperHAT = gatekeeperHAT
        self.gatekeeperPasswordHandle = gatekeeperPasswordHandle
    }

    public init(from reader: inout Parcel.Reader) throws {
        let responseCode = ResponseCode(rawValue: try reader.readInt32())
        guard AndroidRelease.current < .android12 else {
            self.init(
                responseCode: responseCode, timeout: try reader.readInt32(),
                gatekeeperHAT: try reader.readBytes(), gatekeeperPasswordHandle: try reader.readInt64()
            )
            return
        }
        self.init(responseCode: responseCode)
        if responseCode == .retry {
            timeout = try reader.readInt32()
        } else if responseCode == .ok {
            let size = try reader.readInt32()
            if size > 0 {
                // `readByteArray` into an array of `size`, which must match.
                guard let payload = try reader.readBytes(), payload.count == size else {
                    throw ParcelError.invalidLength(size)
                }
                gatekeeperHAT = payload
            }
        }
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(responseCode.rawValue)
        guard AndroidRelease.current < .android12 else {
            parcel.append(timeout)
            if let gatekeeperHAT { parcel.append(bytes: gatekeeperHAT) } else { parcel.appendNullBytes() }
            parcel.append(gatekeeperPasswordHandle)
            return
        }
        if responseCode == .retry {
            parcel.append(timeout)
        } else if responseCode == .ok {
            if let gatekeeperHAT {
                parcel.append(Int32(gatekeeperHAT.count))
                parcel.append(bytes: gatekeeperHAT)
            } else {
                parcel.append(Int32(0))
            }
        }
    }
}
