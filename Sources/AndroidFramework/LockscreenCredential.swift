import Binder

/// `com.android.internal.widget.LockscreenCredential`: a lock screen PIN,
/// password or pattern.
///
/// Matches `LockscreenCredential.writeToParcel` for
/// ``AndroidRelease/current``: the credential type as an `int32`, the
/// credential as a byte array, then, from Android 15, whether it has
/// characters a password may not contain.
///
/// This type holds the secret in an ordinary array: it is not zeroed when
/// the value is released, as Java's `zeroize` does.
public struct LockscreenCredential: BinderParcelable, Hashable, Sendable {

    /// `CREDENTIAL_TYPE_*` in `LockPatternUtils`.
    public struct CredentialType: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        public static let none = Self(rawValue: -1)
        public static let pattern = Self(rawValue: 1)
        public static let pin = Self(rawValue: 3)
        public static let password = Self(rawValue: 4)
    }

    public var type: CredentialType

    /// The credential: pattern cells, PIN digits or password characters, in
    /// the encoding `LockscreenCredential` uses.
    public var credential: [UInt8]?

    /// Whether a password has characters a password may not contain. Not
    /// written before Android 15.
    public var hasInvalidCharacters: Bool

    public init(type: CredentialType, credential: [UInt8]?, hasInvalidCharacters: Bool = false) {
        self.type = type
        self.credential = credential
        self.hasInvalidCharacters = hasInvalidCharacters
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            type: CredentialType(rawValue: try reader.readInt32()), credential: try reader.readBytes(),
            hasInvalidCharacters: AndroidRelease.current >= .android15 ? try reader.readBool() : false
        )
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(type.rawValue)
        if let credential { parcel.append(bytes: credential) } else { parcel.appendNullBytes() }
        if AndroidRelease.current >= .android15 { parcel.append(hasInvalidCharacters) }
    }
}
