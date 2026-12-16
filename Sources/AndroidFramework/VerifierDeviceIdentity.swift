import Binder

/// `android.content.pm.VerifierDeviceIdentity`: a number that tells package
/// verifiers which device this is.
///
/// Matches `VerifierDeviceIdentity.writeToParcel`, unchanged from Android 11
/// through 16. Java also makes a string of it, which is not written.
public struct VerifierDeviceIdentity: BinderParcelable, Hashable, Sendable {

    public var identity: Int64

    public init(identity: Int64) {
        self.identity = identity
    }

    public init(from reader: inout Parcel.Reader) throws {
        identity = try reader.readInt64()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(identity)
    }
}
