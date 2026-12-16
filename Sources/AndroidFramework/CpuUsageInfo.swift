import Binder

/// `android.os.CpuUsageInfo`: how long a processor core has been busy, and
/// how long it has been on, in milliseconds.
///
/// Matches `CpuUsageInfo.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct CpuUsageInfo: BinderParcelable, Hashable, Sendable {

    public var active: Int64
    public var total: Int64

    public init(active: Int64, total: Int64) {
        self.active = active
        self.total = total
    }

    public init(from reader: inout Parcel.Reader) throws {
        active = try reader.readInt64()
        total = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(active)
        parcel.append(total)
    }
}
