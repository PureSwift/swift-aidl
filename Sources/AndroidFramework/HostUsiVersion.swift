import Binder

/// `android.hardware.input.HostUsiVersion`: the version of the Universal
/// Stylus Initiative's protocol that a display supports.
///
/// Matches `HostUsiVersion.writeToParcel`, unchanged from Android 14, which
/// added it, through 16.
public struct HostUsiVersion: BinderParcelable, Hashable, Sendable {

    public var major: Int32
    public var minor: Int32

    public init(major: Int32, minor: Int32) {
        self.major = major
        self.minor = minor
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(major: try reader.readInt32(), minor: try reader.readInt32())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(major)
        parcel.append(minor)
    }
}
