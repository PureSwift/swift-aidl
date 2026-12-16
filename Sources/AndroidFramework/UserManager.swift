import Binder

/// A namespace for types nested in `android.os.UserManager`.
public enum UserManager {}

extension UserManager {

    /// `android.os.UserManager.EnforcingUser`: a user whose administrator set a
    /// restriction.
    ///
    /// Matches `EnforcingUser.writeToParcel`, unchanged from Android 11 through
    /// 16.
    public struct EnforcingUser: BinderParcelable, Hashable, Sendable {

        /// Or `-10000` (`UserHandle.USER_NULL`) when the system set the
        /// restriction.
        public var userId: Int32

        /// `UserManager.RESTRICTION_SOURCE_*`.
        public var restrictionSource: Int32

        public init(userId: Int32, restrictionSource: Int32) {
            self.userId = userId
            self.restrictionSource = restrictionSource
        }

        public init(from reader: inout Parcel.Reader) throws {
            userId = try reader.readInt32()
            restrictionSource = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(userId)
            parcel.append(restrictionSource)
        }
    }
}
