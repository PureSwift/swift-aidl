import Binder

/// `android.service.notification.StatusBarNotification`: a posted
/// notification and who posted it.
///
/// Matches `StatusBarNotification.writeToParcel`, unchanged from Android 11
/// through 16 except for the ``Notification`` inside it.
public struct StatusBarNotification: BinderParcelable, Equatable, Sendable {

    public var packageName: String?

    /// The package that posted it for ``packageName``, usually the same.
    public var opPackageName: String?

    public var id: Int32
    public var tag: String?
    public var uid: Int32
    public var initialPid: Int32
    public var notification: Notification
    public var user: UserHandle

    /// Milliseconds since 1970.
    public var postTime: Int64

    /// The group the system put the notification in, if it did.
    public var overrideGroupKey: String?

    public var instanceId: InstanceId?

    public init(
        packageName: String?, opPackageName: String? = nil, id: Int32, tag: String? = nil, uid: Int32 = 0,
        initialPid: Int32 = 0, notification: Notification, user: UserHandle = .system, postTime: Int64 = 0,
        overrideGroupKey: String? = nil, instanceId: InstanceId? = nil
    ) {
        self.packageName = packageName
        self.opPackageName = opPackageName ?? packageName
        self.id = id
        self.tag = tag
        self.uid = uid
        self.initialPid = initialPid
        self.notification = notification
        self.user = user
        self.postTime = postTime
        self.overrideGroupKey = overrideGroupKey
        self.instanceId = instanceId
    }

    /// What identifies the notification to the system and in a ranking, as
    /// `getKey` builds it.
    public var key: String {
        let key = "\(user.identifier)|\(packageName ?? "null")|\(id)|\(tag ?? "null")|\(uid)"
        guard let overrideGroupKey, notification.isGroupSummary else { return key }
        return key + "|" + overrideGroupKey
    }

    public init(from reader: inout Parcel.Reader) throws {
        packageName = try reader.readString()
        opPackageName = try reader.readString()
        id = try reader.readInt32()
        tag = try reader.readInt32() != 0 ? try reader.readString() : nil
        uid = try reader.readInt32()
        initialPid = try reader.readInt32()
        notification = try Notification(from: &reader)
        user = try UserHandle(from: &reader)
        postTime = try reader.readInt64()
        overrideGroupKey = try reader.readInt32() != 0 ? try reader.readString() : nil
        instanceId = try reader.readPresent(InstanceId.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(packageName)
        parcel.appendOptionalString(opPackageName)
        parcel.append(id)
        parcel.appendPresentString(tag)
        parcel.append(uid)
        parcel.append(initialPid)
        try notification.write(to: &parcel)
        try user.write(to: &parcel)
        parcel.append(postTime)
        parcel.appendPresentString(overrideGroupKey)
        try parcel.appendPresent(instanceId)
    }
}

private extension Parcel {

    /// `1` and a `String16`, or `0`.
    mutating func appendPresentString(_ string: String?) {
        append(Int32(string == nil ? 0 : 1))
        if let string { append(string) }
    }
}
