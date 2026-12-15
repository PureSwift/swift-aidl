import Binder

/// A namespace for types nested in `android.content.pm.PackageInstaller`.
public enum PackageInstaller {}

extension PackageInstaller {

    /// `PackageInstaller.InstallConstraints`: when an update may be installed
    /// without disturbing the user. Added in Android 14.
    ///
    /// Matches `InstallConstraints.writeToParcel`, unchanged from Android 14
    /// through 16: the bits as a byte, which takes an `int32`.
    public struct InstallConstraints: BinderParcelable, OptionSet, Hashable, Sendable {

        public var rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        /// The device is idle.
        public static let deviceIdle = InstallConstraints(rawValue: 1 << 0)

        /// The app is not in the foreground.
        public static let appNotForeground = InstallConstraints(rawValue: 1 << 1)

        /// The user is not interacting with the app, such as by playing music
        /// from it.
        public static let appNotInteracting = InstallConstraints(rawValue: 1 << 2)

        /// The app is not visible on top.
        public static let appNotTopVisible = InstallConstraints(rawValue: 1 << 3)

        /// There is no call.
        public static let notInCall = InstallConstraints(rawValue: 1 << 4)

        /// `InstallConstraints.GENTLE_UPDATE`.
        public static let gentleUpdate: InstallConstraints = [.appNotInteracting]

        public init(from reader: inout Parcel.Reader) throws {
            rawValue = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(rawValue)
        }
    }
}
