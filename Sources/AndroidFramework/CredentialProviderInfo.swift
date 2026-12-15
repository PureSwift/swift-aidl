import Binder

/// `android.credentials.CredentialProviderInfo`: a service that provides
/// credentials, such as a password manager. Added in Android 14.
///
/// Matches `CredentialProviderInfo.writeToParcel` for
/// ``AndroidRelease/current``: the ``ServiceInfo`` with `writeTypedObject`,
/// the flags as `int32`s, then the labels as `CharSequence`s. The
/// capabilities, written with `writeStringList`, come last in Android 14 and
/// after ``isSystemProvider`` from 15, which also adds ``settingsActivity``.
public struct CredentialProviderInfo: BinderParcelable, Equatable, Sendable {

    public var serviceInfo: ServiceInfo?
    public var isSystemProvider: Bool

    /// The credential types it provides, such as
    /// `"android.credentials.TYPE_PASSWORD_CREDENTIAL"`.
    public var capabilities: [String?]
    public var isEnabled: Bool
    public var isPrimary: Bool
    public var overrideLabel: CharSequence?
    public var settingsSubtitle: CharSequence?

    /// Not written before Android 15.
    public var settingsActivity: CharSequence?

    public init(
        serviceInfo: ServiceInfo?, isSystemProvider: Bool = false, capabilities: [String?] = [], isEnabled: Bool = false,
        isPrimary: Bool = false, overrideLabel: CharSequence? = nil, settingsSubtitle: CharSequence? = nil,
        settingsActivity: CharSequence? = nil
    ) {
        self.serviceInfo = serviceInfo
        self.isSystemProvider = isSystemProvider
        self.capabilities = capabilities
        self.isEnabled = isEnabled
        self.isPrimary = isPrimary
        self.overrideLabel = overrideLabel
        self.settingsSubtitle = settingsSubtitle
        self.settingsActivity = settingsActivity
    }

    public init(from reader: inout Parcel.Reader) throws {
        let isAndroid15 = AndroidRelease.current >= .android15
        serviceInfo = try reader.readPresent(ServiceInfo.self)
        isSystemProvider = try reader.readBool()
        capabilities = isAndroid15 ? try reader.readStringArray() ?? [] : []
        isEnabled = try reader.readBool()
        isPrimary = try reader.readBool()
        overrideLabel = try reader.readCharSequence()
        settingsSubtitle = try reader.readCharSequence()
        if isAndroid15 {
            settingsActivity = try reader.readCharSequence()
        } else {
            capabilities = try reader.readStringArray() ?? []
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let isAndroid15 = AndroidRelease.current >= .android15
        try parcel.appendPresent(serviceInfo)
        parcel.append(isSystemProvider)
        if isAndroid15 { parcel.appendStringArray(capabilities) }
        parcel.append(isEnabled)
        parcel.append(isPrimary)
        try parcel.appendCharSequence(overrideLabel)
        try parcel.appendCharSequence(settingsSubtitle)
        if isAndroid15 {
            try parcel.appendCharSequence(settingsActivity)
        } else {
            parcel.appendStringArray(capabilities)
        }
    }
}
