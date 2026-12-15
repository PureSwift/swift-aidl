import Binder

/// `android.appwidget.AppWidgetProviderInfo`: a widget an app offers, as its
/// manifest describes it.
///
/// Matches `AppWidgetProviderInfo.writeToParcel` for
/// ``AndroidRelease/current``: the fields in the order of the properties,
/// with the components and ``ActivityInfo`` written with `writeTypedObject`.
/// Android 12 adds six fields, and 14 and 15 one each.
public struct AppWidgetProviderInfo: BinderParcelable, Equatable, Sendable {

    public var provider: ComponentName?

    /// Pixels, like the other widths and heights.
    public var minWidth: Int32
    public var minHeight: Int32
    public var minResizeWidth: Int32
    public var minResizeHeight: Int32

    /// Not written before Android 12, like the next three.
    public var maxResizeWidth: Int32
    public var maxResizeHeight: Int32

    /// Cells of the launcher's grid, like ``targetCellHeight``.
    public var targetCellWidth: Int32
    public var targetCellHeight: Int32
    public var updatePeriodMillis: Int32

    /// A layout resource, like ``initialKeyguardLayout``.
    public var initialLayout: Int32
    public var initialKeyguardLayout: Int32

    /// The activity that sets the widget up.
    public var configure: ComponentName?
    public var label: String?

    /// A drawable resource, like ``previewImage``.
    public var icon: Int32
    public var previewImage: Int32

    /// A layout resource. Not written before Android 12.
    public var previewLayout: Int32
    public var autoAdvanceViewId: Int32

    /// `RESIZE_HORIZONTAL` (`1`) and `RESIZE_VERTICAL` (`2`) bits.
    public var resizeMode: Int32

    /// `WIDGET_CATEGORY_*` bits, such as `WIDGET_CATEGORY_HOME_SCREEN` (`1`).
    public var widgetCategory: Int32
    public var providerInfo: ActivityInfo?

    /// `WIDGET_FEATURE_*` bits, such as `WIDGET_FEATURE_RECONFIGURABLE`
    /// (`1`).
    public var widgetFeatures: Int32

    /// Not written before Android 12.
    public var descriptionResource: Int32

    /// Not written before Android 14.
    public var isExtendedFromAppWidgetProvider: Bool

    /// The `WIDGET_CATEGORY_*` bits the app has set a preview for. Not
    /// written before Android 15.
    public var generatedPreviewCategories: Int32

    public init(
        provider: ComponentName?, minWidth: Int32 = 0, minHeight: Int32 = 0, minResizeWidth: Int32 = 0,
        minResizeHeight: Int32 = 0, maxResizeWidth: Int32 = 0, maxResizeHeight: Int32 = 0,
        targetCellWidth: Int32 = 0, targetCellHeight: Int32 = 0, updatePeriodMillis: Int32 = 0,
        initialLayout: Int32 = 0, initialKeyguardLayout: Int32 = 0, configure: ComponentName? = nil,
        label: String? = nil, icon: Int32 = 0, previewImage: Int32 = 0, previewLayout: Int32 = 0,
        autoAdvanceViewId: Int32 = -1, resizeMode: Int32 = 0, widgetCategory: Int32 = 0,
        providerInfo: ActivityInfo? = nil, widgetFeatures: Int32 = 0, descriptionResource: Int32 = 0,
        isExtendedFromAppWidgetProvider: Bool = false, generatedPreviewCategories: Int32 = 0
    ) {
        self.provider = provider
        self.minWidth = minWidth
        self.minHeight = minHeight
        self.minResizeWidth = minResizeWidth
        self.minResizeHeight = minResizeHeight
        self.maxResizeWidth = maxResizeWidth
        self.maxResizeHeight = maxResizeHeight
        self.targetCellWidth = targetCellWidth
        self.targetCellHeight = targetCellHeight
        self.updatePeriodMillis = updatePeriodMillis
        self.initialLayout = initialLayout
        self.initialKeyguardLayout = initialKeyguardLayout
        self.configure = configure
        self.label = label
        self.icon = icon
        self.previewImage = previewImage
        self.previewLayout = previewLayout
        self.autoAdvanceViewId = autoAdvanceViewId
        self.resizeMode = resizeMode
        self.widgetCategory = widgetCategory
        self.providerInfo = providerInfo
        self.widgetFeatures = widgetFeatures
        self.descriptionResource = descriptionResource
        self.isExtendedFromAppWidgetProvider = isExtendedFromAppWidgetProvider
        self.generatedPreviewCategories = generatedPreviewCategories
    }

    public init(from reader: inout Parcel.Reader) throws {
        provider = try reader.readPresent(ComponentName.self)
        minWidth = try reader.readInt32()
        minHeight = try reader.readInt32()
        minResizeWidth = try reader.readInt32()
        minResizeHeight = try reader.readInt32()
        maxResizeWidth = AndroidRelease.current >= .android12 ? try reader.readInt32() : 0
        maxResizeHeight = AndroidRelease.current >= .android12 ? try reader.readInt32() : 0
        targetCellWidth = AndroidRelease.current >= .android12 ? try reader.readInt32() : 0
        targetCellHeight = AndroidRelease.current >= .android12 ? try reader.readInt32() : 0
        updatePeriodMillis = try reader.readInt32()
        initialLayout = try reader.readInt32()
        initialKeyguardLayout = try reader.readInt32()
        configure = try reader.readPresent(ComponentName.self)
        label = try reader.readString()
        icon = try reader.readInt32()
        previewImage = try reader.readInt32()
        previewLayout = AndroidRelease.current >= .android12 ? try reader.readInt32() : 0
        autoAdvanceViewId = try reader.readInt32()
        resizeMode = try reader.readInt32()
        widgetCategory = try reader.readInt32()
        providerInfo = try reader.readPresent(ActivityInfo.self)
        widgetFeatures = try reader.readInt32()
        descriptionResource = AndroidRelease.current >= .android12 ? try reader.readInt32() : 0
        isExtendedFromAppWidgetProvider = AndroidRelease.current >= .android14 ? try reader.readBool() : false
        generatedPreviewCategories = AndroidRelease.current >= .android15 ? try reader.readInt32() : 0
    }

    public func write(to parcel: inout Parcel) throws {
        try parcel.appendPresent(provider)
        parcel.append(minWidth)
        parcel.append(minHeight)
        parcel.append(minResizeWidth)
        parcel.append(minResizeHeight)
        if AndroidRelease.current >= .android12 {
            parcel.append(maxResizeWidth)
            parcel.append(maxResizeHeight)
            parcel.append(targetCellWidth)
            parcel.append(targetCellHeight)
        }
        parcel.append(updatePeriodMillis)
        parcel.append(initialLayout)
        parcel.append(initialKeyguardLayout)
        try parcel.appendPresent(configure)
        parcel.appendOptionalString(label)
        parcel.append(icon)
        parcel.append(previewImage)
        if AndroidRelease.current >= .android12 { parcel.append(previewLayout) }
        parcel.append(autoAdvanceViewId)
        parcel.append(resizeMode)
        parcel.append(widgetCategory)
        try parcel.appendPresent(providerInfo)
        parcel.append(widgetFeatures)
        if AndroidRelease.current >= .android12 { parcel.append(descriptionResource) }
        if AndroidRelease.current >= .android14 { parcel.append(isExtendedFromAppWidgetProvider) }
        if AndroidRelease.current >= .android15 { parcel.append(generatedPreviewCategories) }
    }
}
