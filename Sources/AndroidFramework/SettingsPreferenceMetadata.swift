import Binder

/// `android.service.settings.preferences.SettingsPreferenceMetadata`: a
/// setting that other apps can read or change.
///
/// Matches `SettingsPreferenceMetadata.writeToParcel` on Android 16, which
/// added it.
public struct SettingsPreferenceMetadata: BinderParcelable, Equatable, Sendable {

    /// Java does not allow nil.
    public var key: String?

    /// The settings screen it is in. Java does not allow nil.
    public var screenKey: String?
    public var title: String?
    public var summary: String?

    /// The screens that lead to it.
    public var breadcrumbs: [String]

    /// The permissions that reading its value takes.
    public var readPermissions: [String]

    /// The permissions that changing its value takes.
    public var writePermissions: [String]
    public var isEnabled: Bool
    public var isAvailable: Bool
    public var isWritable: Bool

    /// Whether an administrator can turn it off.
    public var isRestricted: Bool

    /// How careful to be in changing it: not at all (`0`), let the user undo
    /// it (`1`), only through ``launchIntent`` (`2`) or not at all from other
    /// apps (`3`).
    public var writeSensitivity: Int32

    /// Opens the setting's screen.
    public var launchIntent: Intent?

    /// Anything else about this setting.
    public var extras: Bundle

    public init(
        key: String?, screenKey: String?, title: String? = nil, summary: String? = nil, breadcrumbs: [String] = [],
        readPermissions: [String] = [], writePermissions: [String] = [], isEnabled: Bool = false,
        isAvailable: Bool = false, isWritable: Bool = false, isRestricted: Bool = false,
        writeSensitivity: Int32 = 0, launchIntent: Intent? = nil, extras: Bundle = Bundle()
    ) {
        self.key = key
        self.screenKey = screenKey
        self.title = title
        self.summary = summary
        self.breadcrumbs = breadcrumbs
        self.readPermissions = readPermissions
        self.writePermissions = writePermissions
        self.isEnabled = isEnabled
        self.isAvailable = isAvailable
        self.isWritable = isWritable
        self.isRestricted = isRestricted
        self.writeSensitivity = writeSensitivity
        self.launchIntent = launchIntent
        self.extras = extras
    }

    public init(from reader: inout Parcel.Reader) throws {
        key = try reader.readString8()
        screenKey = try reader.readString8()
        title = try reader.readString8()
        summary = try reader.readString8()
        breadcrumbs = try reader.readStringArray()?.compactMap { $0 } ?? []
        readPermissions = try reader.readStringArray()?.compactMap { $0 } ?? []
        writePermissions = try reader.readStringArray()?.compactMap { $0 } ?? []
        isEnabled = try reader.readBool()
        isAvailable = try reader.readBool()
        isWritable = try reader.readBool()
        isRestricted = try reader.readBool()
        writeSensitivity = try reader.readInt32()
        launchIntent = try reader.readParcelable(Intent.self)
        extras = try reader.readBundle() ?? Bundle()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendString8(key)
        parcel.appendString8(screenKey)
        parcel.appendString8(title)
        parcel.appendString8(summary)
        parcel.appendStringArray(breadcrumbs)
        parcel.appendStringArray(readPermissions)
        parcel.appendStringArray(writePermissions)
        parcel.append(isEnabled)
        parcel.append(isAvailable)
        parcel.append(isWritable)
        parcel.append(isRestricted)
        parcel.append(writeSensitivity)
        try parcel.appendParcelable(launchIntent)
        try parcel.appendBundle(extras)
    }
}
