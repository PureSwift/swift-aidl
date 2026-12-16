import Binder

/// `android.service.credentials.CallingAppInfo`: the app that asks for a
/// credential.
///
/// Matches `CallingAppInfo.writeToParcel`, unchanged from Android 14, which
/// added it, through 16.
public struct CallingAppInfo: BinderParcelable, Equatable, Sendable {

    /// Java does not allow nil.
    public var packageName: String?

    /// How the app is signed. Java does not allow nil.
    public var signingInfo: SigningInfo?

    /// The website that the app, a browser, asks for.
    public var origin: String?

    public init(packageName: String?, signingInfo: SigningInfo?, origin: String? = nil) {
        self.packageName = packageName
        self.signingInfo = signingInfo
        self.origin = origin
    }

    public init(from reader: inout Parcel.Reader) throws {
        packageName = try reader.readString8()
        signingInfo = try reader.readPresent(SigningInfo.self)
        origin = try reader.readString8()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(packageName)
        try parcel.appendPresent(signingInfo)
        parcel.appendString8(origin)
    }
}
