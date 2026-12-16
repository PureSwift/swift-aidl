import Binder

/// `android.view.textclassifier.SelectionEvent`: something that happened to a
/// text selection.
///
/// Matches `SelectionEvent.writeToParcel`, unchanged from Android 11 through
/// 16.
public struct SelectionEvent: BinderParcelable, Hashable, Sendable {

    /// Where the selection starts, in words, as the app counts them.
    public var absoluteStart: Int32

    public var absoluteEnd: Int32

    /// `SelectionEvent.EVENT_*` or `SelectionEvent.ACTION_*`.
    public var eventType: Int32

    /// `TextClassifier.TYPE_*`, such as `"url"`, or an empty string.
    public var entityType: String?

    public var widgetVersion: String?
    public var packageName: String? = ""

    /// `TextClassifier.WIDGET_TYPE_*`, such as `"textview"`.
    public var widgetType: String? = ""

    /// `SelectionEvent.INVOCATION_*`.
    public var invocationMethod: Int32 = 0

    /// The classifier result that this follows from.
    public var resultId: String?

    public var eventTime: Int64 = 0
    public var durationSinceSessionStart: Int64 = 0
    public var durationSincePreviousEvent: Int64 = 0
    public var eventIndex: Int32 = 0
    public var sessionId: TextClassificationSessionId?

    /// Where the selection starts, in words from where the first one of the
    /// session did.
    public var start: Int32 = 0

    public var end: Int32 = 0

    /// The same, for the selection that the classifier suggested last.
    public var smartStart: Int32 = 0

    public var smartEnd: Int32 = 0

    /// Filled in by the system.
    public var systemTextClassifierMetadata: SystemTextClassifierMetadata?

    public init(absoluteStart: Int32, absoluteEnd: Int32, eventType: Int32, entityType: String? = "") {
        self.absoluteStart = absoluteStart
        self.absoluteEnd = absoluteEnd
        self.eventType = eventType
        self.entityType = entityType
    }

    public init(from reader: inout Parcel.Reader) throws {
        absoluteStart = try reader.readInt32()
        absoluteEnd = try reader.readInt32()
        eventType = try reader.readInt32()
        entityType = try reader.readString()
        widgetVersion = try reader.readInt32() == 0 ? nil : try reader.readString()
        packageName = try reader.readString()
        widgetType = try reader.readString()
        invocationMethod = try reader.readInt32()
        resultId = try reader.readString()
        eventTime = try reader.readInt64()
        durationSinceSessionStart = try reader.readInt64()
        durationSincePreviousEvent = try reader.readInt64()
        eventIndex = try reader.readInt32()
        sessionId = try reader.readPresent(TextClassificationSessionId.self)
        start = try reader.readInt32()
        end = try reader.readInt32()
        smartStart = try reader.readInt32()
        smartEnd = try reader.readInt32()
        systemTextClassifierMetadata = try reader.readParcelable(SystemTextClassifierMetadata.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(absoluteStart)
        parcel.append(absoluteEnd)
        parcel.append(eventType)
        parcel.appendOptionalString(entityType)
        parcel.appendPresentString(widgetVersion)
        parcel.appendOptionalString(packageName)
        parcel.appendOptionalString(widgetType)
        parcel.append(invocationMethod)
        parcel.appendOptionalString(resultId)
        parcel.append(eventTime)
        parcel.append(durationSinceSessionStart)
        parcel.append(durationSincePreviousEvent)
        parcel.append(eventIndex)
        try parcel.appendPresent(sessionId)
        parcel.append(start)
        parcel.append(end)
        parcel.append(smartStart)
        parcel.append(smartEnd)
        try parcel.appendParcelable(systemTextClassifierMetadata)
    }
}
