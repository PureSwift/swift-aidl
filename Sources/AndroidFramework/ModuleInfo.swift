import Binder

/// `android.content.pm.ModuleInfo`: a system module, such as an APEX.
///
/// Matches `ModuleInfo.writeToParcel` for ``AndroidRelease/current``: the
/// name as a `CharSequence` (plain text only), the package name as a string,
/// whether it is hidden as an `int32`, the APEX module name as a string,
/// then, from Android 15, the packages of the APKs in the APEX with
/// `writeStringList`.
public struct ModuleInfo: BinderParcelable, Hashable, Sendable {

    public var name: String?
    public var packageName: String?
    public var isHidden: Bool
    public var apexModuleName: String?

    /// Not written before Android 15.
    public var apkInApexPackageNames: [String?]?

    public init(
        name: String?, packageName: String?, isHidden: Bool = false, apexModuleName: String? = nil,
        apkInApexPackageNames: [String?]? = nil
    ) {
        self.name = name
        self.packageName = packageName
        self.isHidden = isHidden
        self.apexModuleName = apexModuleName
        self.apkInApexPackageNames = apkInApexPackageNames
    }

    public init(from reader: inout Parcel.Reader) throws {
        name = try reader.readCharSequence()
        packageName = try reader.readString()
        isHidden = try reader.readBool()
        apexModuleName = try reader.readString()
        apkInApexPackageNames = AndroidRelease.current >= .android15 ? try reader.readStringArray() : nil
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendCharSequence(name)
        parcel.appendOptionalString(packageName)
        parcel.append(isHidden)
        parcel.appendOptionalString(apexModuleName)
        if AndroidRelease.current >= .android15 { parcel.appendStringArray(apkInApexPackageNames) }
    }
}
