import Binder

/// `android.app.smartspace.SmartspaceTarget`: a card for the launcher or lock
/// screen to show at a glance, such as the weather or a coming event.
///
/// Matches `SmartspaceTarget.writeToParcel` for ``AndroidRelease/current``,
/// from Android 12, which added it. Android 13 adds ``templateData``, by Java
/// class name, and 15 ``remoteViews``.
public struct SmartspaceTarget: BinderParcelable, Equatable, Sendable {

    public var id: String?
    public var headerAction: SmartspaceAction?
    public var baseAction: SmartspaceAction?
    public var creationTimeMillis: Int64 = 0
    public var expiryTimeMillis: Int64 = 0
    public var score: Float = 0
    public var actionChips: [SmartspaceAction] = []
    public var iconGrid: [SmartspaceAction] = []

    /// `FEATURE_*`.
    public var featureType: Int32

    /// The card has private content.
    public var isSensitive = false

    public var shouldShowExpanded = false
    public var sourceNotificationKey: String?

    /// What made the card.
    public var componentName: ComponentName?

    public var userHandle: UserHandle?
    public var associatedTargetId: String?
    public var sliceUri: Uri?
    public var widget: AppWidgetProviderInfo?

    /// Android 13 and later.
    public var templateData: SmartspaceTemplateData?

    /// Android 15 and later.
    public var remoteViews: RemoteViews?

    public init(id: String, componentName: ComponentName, userHandle: UserHandle, featureType: Int32 = 0) {
        self.id = id
        self.componentName = componentName
        self.userHandle = userHandle
        self.featureType = featureType
    }

    public init(from reader: inout Parcel.Reader) throws {
        let release = AndroidRelease.current
        id = try reader.readString()
        headerAction = try reader.readPresent(SmartspaceAction.self)
        baseAction = try reader.readPresent(SmartspaceAction.self)
        creationTimeMillis = try reader.readInt64()
        expiryTimeMillis = try reader.readInt64()
        score = try reader.readFloat()
        actionChips = try reader.readTypedArray(SmartspaceAction.self) ?? []
        iconGrid = try reader.readTypedArray(SmartspaceAction.self) ?? []
        featureType = try reader.readInt32()
        isSensitive = try reader.readBool()
        shouldShowExpanded = try reader.readBool()
        sourceNotificationKey = try reader.readString()
        componentName = try reader.readPresent(ComponentName.self)
        userHandle = try reader.readPresent(UserHandle.self)
        associatedTargetId = try reader.readString()
        sliceUri = try reader.readPresent(Uri.self)
        widget = try reader.readPresent(AppWidgetProviderInfo.self)
        if release >= .android13 { templateData = try SmartspaceTemplateData.readParcelable(from: &reader) }
        if release >= .android15 { remoteViews = try reader.readPresent(RemoteViews.self) }
    }

    public func write(to parcel: inout Parcel) throws {
        let release = AndroidRelease.current
        parcel.appendOptionalString(id)
        try parcel.appendPresent(headerAction)
        try parcel.appendPresent(baseAction)
        parcel.append(creationTimeMillis)
        parcel.append(expiryTimeMillis)
        parcel.appendFloat(score)
        try parcel.appendTypedArray(actionChips)
        try parcel.appendTypedArray(iconGrid)
        parcel.append(featureType)
        parcel.append(isSensitive)
        parcel.append(shouldShowExpanded)
        parcel.appendOptionalString(sourceNotificationKey)
        try parcel.appendPresent(componentName)
        try parcel.appendPresent(userHandle)
        parcel.appendOptionalString(associatedTargetId)
        try parcel.appendPresent(sliceUri)
        try parcel.appendPresent(widget)
        if release >= .android13 { try SmartspaceTemplateData.write(templateData, to: &parcel) }
        if release >= .android15 { try parcel.appendPresent(remoteViews) }
    }
}

/// `android.app.smartspace.SmartspaceAction`: text and an icon on a
/// ``SmartspaceTarget``, and what tapping it does.
///
/// Matches `SmartspaceAction.writeToParcel`, unchanged from Android 12, which
/// added it, through 16.
public struct SmartspaceAction: BinderParcelable, Equatable, Sendable {

    public var id: String?
    public var icon: Icon?
    public var title: CharSequence?
    public var subtitle: CharSequence?
    public var contentDescription: CharSequence?
    public var pendingIntent: PendingIntent?
    public var intent: Intent?
    public var userHandle: UserHandle?
    public var extras: Bundle?

    public init(id: String, title: CharSequence) {
        self.id = id
        self.title = title
    }

    public init(from reader: inout Parcel.Reader) throws {
        id = try reader.readString()
        icon = try reader.readPresent(Icon.self)
        title = try reader.readCharSequence()
        subtitle = try reader.readCharSequence()
        contentDescription = try reader.readCharSequence()
        pendingIntent = try reader.readPresent(PendingIntent.self)
        intent = try reader.readPresent(Intent.self)
        userHandle = try reader.readPresent(UserHandle.self)
        extras = try reader.readBundle()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(id)
        try parcel.appendPresent(icon)
        try parcel.appendCharSequence(title)
        try parcel.appendCharSequence(subtitle)
        try parcel.appendCharSequence(contentDescription)
        try parcel.appendPresent(pendingIntent)
        try parcel.appendPresent(intent)
        try parcel.appendPresent(userHandle)
        try parcel.appendBundle(extras)
    }
}

/// `android.app.smartspace.SmartspaceTargetEvent`: what the user did with a
/// ``SmartspaceTarget``.
///
/// Matches `SmartspaceTargetEvent.writeToParcel`, unchanged from Android 12,
/// which added it, through 16: the target by Java class name, the action's ID
/// and the event.
public struct SmartspaceTargetEvent: BinderParcelable, Equatable, Sendable {

    public var target: SmartspaceTarget?
    public var actionId: String?

    /// `EVENT_*`.
    public var eventType: Int32

    public init(target: SmartspaceTarget? = nil, actionId: String? = nil, eventType: Int32) {
        self.target = target
        self.actionId = actionId
        self.eventType = eventType
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            target: try reader.readParcelable(SmartspaceTarget.self), actionId: try reader.readString(),
            eventType: try reader.readInt32()
        )
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendParcelable(target)
        parcel.appendOptionalString(actionId)
        parcel.append(eventType)
    }
}
