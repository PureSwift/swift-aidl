import Binder

/// `android.app.AutomaticZenRule`: a rule that turns on Do Not Disturb, or
/// from Android 15 a mode, when its condition is met.
///
/// Matches `AutomaticZenRule.writeToParcel` for ``AndroidRelease/current``:
/// whether it is enabled as an `int32`, the name as `1` followed by a
/// string or `0` for none, the interruption filter as an `int32`, the
/// condition id as `writeParcelable` writes a ``Uri``, the owner and
/// configuration activity as `writeParcelable` writes a ``ComponentName``,
/// the creation time as an `int64`, the policy as `writeParcelable` writes
/// a ``ZenPolicy``, before Android 16 whether it was modified, from
/// Android 12 the package as a string, then, from Android 15, the device
/// effects as `writeParcelable` writes a ``ZenDeviceEffects``, whether it
/// can be invoked manually, the icon resource as an `int32`, the trigger
/// description as a string, and the type as an `int32`. Android 16 writes
/// its strings as `String8`s.
///
/// On Android 15 the fields it added depend on the `android.app.modes_api`
/// flag, which is enabled in the Android 15 release configuration. Java
/// trims long strings and URIs when it reads them; these are kept as
/// written. The `Uri` is written behind `android.net.Uri$StringUri`, and
/// any of its subclasses' names is read.
public struct AutomaticZenRule: BinderParcelable, Hashable, Sendable {

    /// `TYPE_*`, such as `TYPE_BEDTIME` (`3`).
    public struct RuleType: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        public static let unknown = Self(rawValue: -1)
        public static let other = Self(rawValue: 0)
        public static let scheduleTime = Self(rawValue: 1)
        public static let scheduleCalendar = Self(rawValue: 2)
        public static let bedtime = Self(rawValue: 3)
        public static let driving = Self(rawValue: 4)
        public static let immersive = Self(rawValue: 5)
        public static let theater = Self(rawValue: 6)
        public static let managed = Self(rawValue: 7)
    }

    public var isEnabled: Bool
    public var name: String?

    /// `NotificationManager.INTERRUPTION_FILTER_*`, such as
    /// `INTERRUPTION_FILTER_PRIORITY` (`2`).
    public var interruptionFilter: Int32

    /// The condition that turns the rule on.
    public var conditionId: Uri?

    /// The condition provider service.
    public var owner: ComponentName?
    public var configurationActivity: ComponentName?

    /// Milliseconds since the epoch.
    public var creationTime: Int64
    public var zenPolicy: ZenPolicy?

    /// Whether the user changed the rule. Written before Android 16 only.
    public var isModified: Bool

    /// Not written before Android 12.
    public var package: String?

    /// Not written before Android 15.
    public var deviceEffects: ZenDeviceEffects?

    /// Not written before Android 15.
    public var allowManualInvocation: Bool

    /// Not written before Android 15.
    public var iconResId: Int32

    /// Not written before Android 15.
    public var triggerDescription: String?

    /// Not written before Android 15.
    public var type: RuleType

    public init(
        name: String?, isEnabled: Bool = true, interruptionFilter: Int32 = 2, conditionId: Uri? = nil,
        owner: ComponentName? = nil, configurationActivity: ComponentName? = nil, creationTime: Int64 = 0,
        zenPolicy: ZenPolicy? = nil, isModified: Bool = false, package: String? = nil,
        deviceEffects: ZenDeviceEffects? = nil, allowManualInvocation: Bool = false, iconResId: Int32 = 0,
        triggerDescription: String? = nil, type: RuleType = .unknown
    ) {
        self.name = name
        self.isEnabled = isEnabled
        self.interruptionFilter = interruptionFilter
        self.conditionId = conditionId
        self.owner = owner
        self.configurationActivity = configurationActivity
        self.creationTime = creationTime
        self.zenPolicy = zenPolicy
        self.isModified = isModified
        self.package = package
        self.deviceEffects = deviceEffects
        self.allowManualInvocation = allowManualInvocation
        self.iconResId = iconResId
        self.triggerDescription = triggerDescription
        self.type = type
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        func string() throws -> String? { release >= .android16 ? try reader.readString8() : try reader.readString() }
        let isEnabled = try reader.readInt32() == 1
        self.init(name: try reader.readInt32() == 1 ? try string() : nil, isEnabled: isEnabled)
        interruptionFilter = try reader.readInt32()
        if let className = try reader.readString() {
            guard Condition.uriClassNames.contains(className) else {
                throw ParcelableClassError(expected: "android.net.Uri$StringUri", actual: className)
            }
            conditionId = try Uri(from: &reader)
        }
        owner = try reader.readParcelable(ComponentName.self)
        configurationActivity = try reader.readParcelable(ComponentName.self)
        creationTime = try reader.readInt64()
        zenPolicy = try reader.readParcelable(ZenPolicy.self)
        if release < .android16 { isModified = try reader.readInt32() == 1 }
        if release >= .android12 { package = try string() }
        if release >= .android15 {
            deviceEffects = try reader.readParcelable(ZenDeviceEffects.self)
            allowManualInvocation = try reader.readBool()
            iconResId = try reader.readInt32()
            triggerDescription = try string()
            type = RuleType(rawValue: try reader.readInt32())
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        func append(_ string: String?) {
            if release >= .android16 { parcel.appendString8(string) } else { parcel.appendOptionalString(string) }
        }
        parcel.append(Int32(isEnabled ? 1 : 0))
        if let name {
            parcel.append(Int32(1))
            append(name)
        } else {
            parcel.append(Int32(0))
        }
        parcel.append(interruptionFilter)
        if let conditionId {
            parcel.append("android.net.Uri$StringUri")
            try conditionId.write(to: &parcel)
        } else {
            parcel.appendNullString()
        }
        try parcel.appendParcelable(owner)
        try parcel.appendParcelable(configurationActivity)
        parcel.append(creationTime)
        try parcel.appendParcelable(zenPolicy)
        if release < .android16 { parcel.append(Int32(isModified ? 1 : 0)) }
        if release >= .android12 { append(package) }
        if release >= .android15 {
            try parcel.appendParcelable(deviceEffects)
            parcel.append(allowManualInvocation)
            parcel.append(iconResId)
            append(triggerDescription)
            parcel.append(type.rawValue)
        }
    }
}
