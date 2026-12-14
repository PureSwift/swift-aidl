import Binder

/// `android.service.notification.NotificationListenerFilter`: which
/// notifications a listener gets. Added in Android 12.
///
/// Matches `NotificationListenerFilter.writeToParcel` for
/// ``AndroidRelease/current``: the types as an `int32`, then the packages
/// with `writeArraySet`: a count (`-1` for null), then each as `writeValue`
/// writes a ``VersionedPackage``.
public struct NotificationListenerFilter: BinderParcelable, Hashable, Sendable {

    /// The types a filter allows by default: conversations, alerting, silent and ongoing.
    public static let defaultTypes: Int32 = 1 | 2 | 4 | 8

    /// `NotificationListenerService.FLAG_FILTER_TYPE_*` bits.
    public var allowedNotificationTypes: Int32

    /// A set in Java, which keeps its elements in order of hash code.
    public var disallowedPackages: [VersionedPackage]?

    public init(
        allowedNotificationTypes: Int32 = Self.defaultTypes, disallowedPackages: [VersionedPackage]? = []
    ) {
        self.allowedNotificationTypes = allowedNotificationTypes
        self.disallowedPackages = disallowedPackages
    }

    public init(from reader: inout Parcel.Reader) throws {
        allowedNotificationTypes = try reader.readInt32()
        disallowedPackages = try reader.readParcelableList(VersionedPackage.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(allowedNotificationTypes)
        try parcel.appendParcelableList(disallowedPackages)
    }
}
