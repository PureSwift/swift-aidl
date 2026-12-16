import Binder

/// `android.view.textclassifier.TextClassificationContext`: where the text to
/// classify is shown.
///
/// Matches `TextClassificationContext.writeToParcel`, unchanged from Android
/// 11 through 16.
public struct TextClassificationContext: BinderParcelable, Hashable, Sendable {

    public var packageName: String?

    /// `TextClassifier.WIDGET_TYPE_*`, such as `"textview"`.
    public var widgetType: String?

    public var widgetVersion: String?

    /// Filled in by the system.
    public var systemTextClassifierMetadata: SystemTextClassifierMetadata?

    public init(
        packageName: String?, widgetType: String?, widgetVersion: String? = nil,
        systemTextClassifierMetadata: SystemTextClassifierMetadata? = nil
    ) {
        self.packageName = packageName
        self.widgetType = widgetType
        self.widgetVersion = widgetVersion
        self.systemTextClassifierMetadata = systemTextClassifierMetadata
    }

    public init(from reader: inout Parcel.Reader) throws {
        packageName = try reader.readString()
        widgetType = try reader.readString()
        widgetVersion = try reader.readString()
        systemTextClassifierMetadata = try reader.readParcelable(SystemTextClassifierMetadata.self)
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.appendOptionalString(packageName)
        parcel.appendOptionalString(widgetType)
        parcel.appendOptionalString(widgetVersion)
        try parcel.appendParcelable(systemTextClassifierMetadata)
    }
}
