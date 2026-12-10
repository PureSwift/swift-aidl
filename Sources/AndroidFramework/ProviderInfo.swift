import Binder

/// `android.content.pm.ProviderInfo`: a content provider declared in a
/// manifest.
///
/// Matches `ProviderInfo.writeToParcel` as of Android 16.
public struct ProviderInfo: BinderParcelable, Equatable, Sendable {

    /// The fields shared with other components.
    public var component: ComponentInfo

    /// The provider's authorities, separated by `;`.
    public var authority: String?

    public var readPermission: String?
    public var writePermission: String?
    public var grantUriPermissions = false
    public var forceUriPermissions = false

    /// The paths whose URIs may be granted, when not all may.
    public var uriPermissionPatterns: [PatternMatcher]?

    /// Permissions that apply to particular paths.
    public var pathPermissions: [PathPermission]?

    public var multiprocess = false
    public var initOrder: Int32 = 0

    /// `FLAG_*` bits.
    public var flags: Int32 = 0

    public var isSyncable = false

    public init(_ component: ComponentInfo = ComponentInfo()) {
        self.component = component
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(try ComponentInfo(from: &reader))
        authority = try reader.readString8()
        readPermission = try reader.readString8()
        writePermission = try reader.readString8()
        grantUriPermissions = try reader.readBool()
        forceUriPermissions = try reader.readBool()
        uriPermissionPatterns = try reader.readTypedArray(PatternMatcher.self)
        pathPermissions = try reader.readTypedArray(PathPermission.self)
        multiprocess = try reader.readBool()
        initOrder = try reader.readInt32()
        flags = try reader.readInt32()
        isSyncable = try reader.readBool()
    }

    public func write(to parcel: inout Parcel) throws {
        try component.write(to: &parcel)
        parcel.appendString8(authority)
        parcel.appendString8(readPermission)
        parcel.appendString8(writePermission)
        parcel.append(grantUriPermissions)
        parcel.append(forceUriPermissions)
        try parcel.appendTypedArray(uriPermissionPatterns)
        try parcel.appendTypedArray(pathPermissions)
        parcel.append(multiprocess)
        parcel.append(initOrder)
        parcel.append(flags)
        parcel.append(isSyncable)
    }
}

/// `android.content.pm.PathPermission`: a permission that applies to the
/// provider paths matching a pattern.
///
/// Matches `PathPermission.writeToParcel`: the ``PatternMatcher``, then the
/// read and write permissions as `String16`s.
public struct PathPermission: BinderParcelable, Equatable, Sendable {

    public var pattern: PatternMatcher
    public var readPermission: String?
    public var writePermission: String?

    public init(_ pattern: PatternMatcher, readPermission: String?, writePermission: String?) {
        self.pattern = pattern
        self.readPermission = readPermission
        self.writePermission = writePermission
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            try PatternMatcher(from: &reader),
            readPermission: try reader.readString(), writePermission: try reader.readString()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        try pattern.write(to: &parcel)
        if let readPermission { parcel.append(readPermission) } else { parcel.appendNullString() }
        if let writePermission { parcel.append(writePermission) } else { parcel.appendNullString() }
    }
}
