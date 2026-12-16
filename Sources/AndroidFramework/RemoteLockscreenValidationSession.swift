import Binder

/// `android.app.RemoteLockscreenValidationSession`: lets another device check
/// this one's screen lock, as when moving to a new phone.
///
/// Matches `RemoteLockscreenValidationSession.writeToParcel`, unchanged from
/// Android 14, which added it, through 16.
public struct RemoteLockscreenValidationSession: BinderParcelable, Hashable, Sendable {

    /// `KeyguardManager.PASSWORD` (`0`), `PIN` (`1`) or `PATTERN` (`2`).
    public var lockType: Int32

    /// The public key to encrypt the guess with, in the secure box encoding.
    /// Java does not allow nil.
    public var sourcePublicKey: [UInt8]?

    /// How many guesses are left.
    public var remainingAttempts: Int32

    public init(lockType: Int32 = 0, sourcePublicKey: [UInt8]?, remainingAttempts: Int32 = 0) {
        self.lockType = lockType
        self.sourcePublicKey = sourcePublicKey
        self.remainingAttempts = remainingAttempts
    }

    public init(from reader: inout Parcel.Reader) throws {
        lockType = try reader.readInt32()
        sourcePublicKey = try reader.readBytes()
        remainingAttempts = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(lockType)
        parcel.appendByteArray(sourcePublicKey)
        parcel.append(remainingAttempts)
    }
}
