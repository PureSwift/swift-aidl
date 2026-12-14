import Binder

/// `android.hardware.biometrics.BiometricSourceType`: a kind of biometric
/// sensor.
///
/// Matches `BiometricSourceType.writeToParcel`, unchanged from Android 11
/// through 16: the name of the Java constant as a string.
public enum BiometricSourceType: String, BinderParcelable, Hashable, Sendable, CaseIterable {

    case fingerprint = "FINGERPRINT"
    case face = "FACE"
    case iris = "IRIS"

    public init(from reader: inout Parcel.Reader) throws {
        let name = try reader.readString()
        guard let value = name.flatMap(Self.init(rawValue:)) else {
            throw BiometricSourceTypeError.unknownName(name)
        }
        self = value
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(rawValue)
    }
}

/// Errors reading a ``BiometricSourceType``.
public enum BiometricSourceTypeError: Error, Equatable, Sendable {

    /// A name that is not one of the Java constants.
    case unknownName(String?)
}
