import Binder

/// `android.content.om.OverlayInfo`: the state of a runtime resource
/// overlay package.
///
/// Matches `OverlayInfo.writeToParcel` for ``AndroidRelease/current``: the
/// package name, from Android 12 the overlay name, the target package name,
/// target overlayable name, category and base code path as strings, the
/// state, user id and priority as `int32`s, whether it is mutable, from
/// Android 12 whether it is fabricated, then, from Android 16, its
/// constraints as a typed array.
public struct OverlayInfo: BinderParcelable, Hashable, Sendable {

    /// `OverlayInfo.STATE_*`, such as `STATE_ENABLED` (`3`).
    public struct State: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int32

        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }

        public static let unknown = Self(rawValue: -1)
        public static let missingTarget = Self(rawValue: 0)
        public static let noIdmap = Self(rawValue: 1)
        public static let disabled = Self(rawValue: 2)
        public static let enabled = Self(rawValue: 3)
        public static let targetIsBeingReplaced = Self(rawValue: 4)
        public static let overlayIsBeingReplaced = Self(rawValue: 5)
        public static let enabledImmutable = Self(rawValue: 6)
        public static let systemUpdateUninstall = Self(rawValue: 7)
    }

    public var packageName: String?

    /// The overlay's name in a fabricated overlay. Not written before
    /// Android 12.
    public var overlayName: String?
    public var targetPackageName: String?
    public var targetOverlayableName: String?
    public var category: String?
    public var baseCodePath: String?
    public var state: State
    public var userId: Int32
    public var priority: Int32
    public var isMutable: Bool

    /// Not written before Android 12.
    public var isFabricated: Bool

    /// Where the overlay applies. Not written before Android 16.
    public var constraints: [OverlayConstraint]

    public init(
        packageName: String?, overlayName: String? = nil, targetPackageName: String?,
        targetOverlayableName: String? = nil, category: String? = nil, baseCodePath: String?, state: State,
        userId: Int32, priority: Int32 = 0, isMutable: Bool = true, isFabricated: Bool = false,
        constraints: [OverlayConstraint] = []
    ) {
        self.packageName = packageName
        self.overlayName = overlayName
        self.targetPackageName = targetPackageName
        self.targetOverlayableName = targetOverlayableName
        self.category = category
        self.baseCodePath = baseCodePath
        self.state = state
        self.userId = userId
        self.priority = priority
        self.isMutable = isMutable
        self.isFabricated = isFabricated
        self.constraints = constraints
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        packageName = try reader.readString()
        overlayName = release >= .android12 ? try reader.readString() : nil
        targetPackageName = try reader.readString()
        targetOverlayableName = try reader.readString()
        category = try reader.readString()
        baseCodePath = try reader.readString()
        state = State(rawValue: try reader.readInt32())
        userId = try reader.readInt32()
        priority = try reader.readInt32()
        isMutable = try reader.readBool()
        isFabricated = release >= .android12 ? try reader.readBool() : false
        constraints = release >= .android16 ? try reader.readTypedArray(OverlayConstraint.self) ?? [] : []
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendOptionalString(packageName)
        if release >= .android12 { parcel.appendOptionalString(overlayName) }
        parcel.appendOptionalString(targetPackageName)
        parcel.appendOptionalString(targetOverlayableName)
        parcel.appendOptionalString(category)
        parcel.appendOptionalString(baseCodePath)
        parcel.append(state.rawValue)
        parcel.append(userId)
        parcel.append(priority)
        parcel.append(isMutable)
        if release >= .android12 { parcel.append(isFabricated) }
        if release >= .android16 { try parcel.appendTypedArray(constraints) }
    }
}

/// `android.content.om.OverlayConstraint`: a display or device an overlay
/// is limited to. Added in Android 16.
///
/// Matches `OverlayConstraint.writeToParcel`: the type, then the value, each
/// an `int32`.
public struct OverlayConstraint: BinderParcelable, Hashable, Sendable {

    /// `TYPE_DISPLAY_ID`: ``value`` is a display id.
    public static let typeDisplayId: Int32 = 0

    /// `TYPE_DEVICE_ID`: ``value`` is a virtual device id.
    public static let typeDeviceId: Int32 = 1

    public var type: Int32
    public var value: Int32

    public init(type: Int32, value: Int32) {
        self.type = type
        self.value = value
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(type: try reader.readInt32(), value: try reader.readInt32())
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(type)
        parcel.append(value)
    }
}
