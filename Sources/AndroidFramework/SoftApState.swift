import Binder

/// `android.net.wifi.SoftApState`: whether a Wi-Fi hotspot is on.
///
/// Matches `SoftApState.writeToParcel`, unchanged from Android 15, which added
/// it, through 16, but for the fields of ``tetheringRequest``.
public struct SoftApState: BinderParcelable, Equatable, Sendable {

    /// `WIFI_AP_STATE_*`: from `10` to `14`, disabling, disabled, enabling,
    /// enabled and failed.
    public var state: Int32

    /// `SAP_START_FAILURE_*`, when it failed.
    public var failureReason: Int32

    /// What turned it on.
    public var tetheringRequest: TetheringRequest?

    /// The network interface, such as `wlan1`.
    public var interfaceName: String?

    public init(
        state: Int32, failureReason: Int32 = 0, tetheringRequest: TetheringRequest? = nil, interfaceName: String? = nil
    ) {
        self.state = state
        self.failureReason = failureReason
        self.tetheringRequest = tetheringRequest
        self.interfaceName = interfaceName
    }

    public init(from reader: inout Parcel.Reader) throws {
        state = try reader.readInt32()
        failureReason = try reader.readInt32()
        tetheringRequest = try reader.readParcelable(TetheringRequest.self)
        interfaceName = try reader.readString()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(state)
        parcel.append(failureReason)
        try parcel.appendParcelable(tetheringRequest)
        parcel.appendOptionalString(interfaceName)
    }
}
