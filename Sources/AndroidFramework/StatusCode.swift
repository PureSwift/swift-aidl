import Binder

/// `com.android.ims.internal.uce.common.StatusCode`: the result of an IMS
/// User Capability Exchange (UCE) request.
///
/// Matches `StatusCode.writeToParcel`: the code as an `int32`. Codes outside
/// the named ones are kept as they arrived.
public struct StatusCode: BinderParcelable, RawRepresentable, Hashable, Sendable {

    public var rawValue: Int32

    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.rawValue = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(rawValue)
    }
}

public extension StatusCode {

    /// `UCE_SUCCESS`.
    static let success = StatusCode(rawValue: 0)
    /// `UCE_FAILURE`.
    static let failure = StatusCode(rawValue: 1)
    /// `UCE_SUCCESS_ASYC_UPDATE`: accepted, with the result to follow.
    static let successAsyncUpdate = StatusCode(rawValue: 2)
    /// `UCE_INVALID_SERVICE_HANDLE`.
    static let invalidServiceHandle = StatusCode(rawValue: 3)
    /// `UCE_INVALID_LISTENER_HANDLE`.
    static let invalidListenerHandle = StatusCode(rawValue: 4)
    /// `UCE_INVALID_PARAM`.
    static let invalidParameter = StatusCode(rawValue: 5)
    /// `UCE_FETCH_ERROR`.
    static let fetchError = StatusCode(rawValue: 6)
    /// `UCE_REQUEST_TIMEOUT`.
    static let requestTimeout = StatusCode(rawValue: 7)
    /// `UCE_INSUFFICIENT_MEMORY`.
    static let insufficientMemory = StatusCode(rawValue: 8)
    /// `UCE_LOST_NET`.
    static let lostNetwork = StatusCode(rawValue: 9)
    /// `UCE_NOT_SUPPORTED`.
    static let notSupported = StatusCode(rawValue: 10)
    /// `UCE_NOT_FOUND`.
    static let notFound = StatusCode(rawValue: 11)
    /// `UCE_SERVICE_UNAVAILABLE`.
    static let serviceUnavailable = StatusCode(rawValue: 12)
    /// `UCE_NO_CHANGE_IN_CAP`.
    static let noChangeInCapabilities = StatusCode(rawValue: 13)
    /// `UCE_SERVICE_UNKNOWN`.
    static let serviceUnknown = StatusCode(rawValue: 14)
    /// `UCE_INVALID_FEATURE_TAG`.
    static let invalidFeatureTag = StatusCode(rawValue: 15)
    /// `UCE_SERVICE_AVAILABLE`.
    static let serviceAvailable = StatusCode(rawValue: 16)
}
