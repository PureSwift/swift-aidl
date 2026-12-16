import Binder

/// `android.content.pm.InstallSourceInfo`: how an app was installed.
///
/// Matches `InstallSourceInfo.writeToParcel` for ``AndroidRelease/current``:
/// the signing details by Java class name, between the names. Android 13 adds
/// ``packageSource`` and 14 ``updateOwnerPackageName``.
public struct InstallSourceInfo: BinderParcelable, Equatable, Sendable {

    /// The app that asked for the install.
    public var initiatingPackageName: String?

    public var initiatingPackageSigningInfo: SigningInfo?

    /// The app that the installer says it was on behalf of.
    public var originatingPackageName: String?

    /// The app that counts as the installer, which can be changed.
    public var installingPackageName: String?

    /// The only app that can update it without asking. Android 14 and later.
    public var updateOwnerPackageName: String?

    /// `PackageInstaller.PACKAGE_SOURCE_*`. Android 13 and later.
    public var packageSource: Int32 = 0

    public init(initiatingPackageName: String? = nil, installingPackageName: String? = nil) {
        self.initiatingPackageName = initiatingPackageName
        self.installingPackageName = installingPackageName
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        initiatingPackageName = try reader.readString()
        initiatingPackageSigningInfo = try reader.readParcelable(SigningInfo.self)
        originatingPackageName = try reader.readString()
        installingPackageName = try reader.readString()
        if release >= .android14 { updateOwnerPackageName = try reader.readString8() }
        if release >= .android13 { packageSource = try reader.readInt32() }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendOptionalString(initiatingPackageName)
        try parcel.appendParcelable(initiatingPackageSigningInfo)
        parcel.appendOptionalString(originatingPackageName)
        parcel.appendOptionalString(installingPackageName)
        if release >= .android14 { parcel.appendString8(updateOwnerPackageName) }
        if release >= .android13 { parcel.append(packageSource) }
    }
}
