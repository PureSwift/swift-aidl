import Binder

/// `android.app.smartspace.uitemplatedata.BaseTemplateData` and its
/// subclasses: the parts of a ``SmartspaceTarget``, laid out by a template.
///
/// Matches each class's `writeToParcel`, unchanged from Android 13, which
/// added them, through 16: the fields they share, then the class's own.
public struct SmartspaceTemplateData: Equatable, Sendable {

    public var common: Common
    public var content: Content

    public init(_ common: Common, content: Content = .basic) {
        self.common = common
        self.content = content
    }

    /// The fields of `BaseTemplateData` itself.
    public struct Common: BinderParcelable, Equatable, Sendable {

        /// `SmartspaceTarget.UI_TEMPLATE_*`.
        public var templateType: Int32

        public var primaryItem: Item?
        public var subtitleItem: Item?
        public var subtitleSupplementalItem: Item?
        public var supplementalLineItem: Item?
        public var supplementalAlarmItem: Item?

        /// How much of the width it takes next to others.
        public var layoutWeight: Int32 = 0

        public init(templateType: Int32, primaryItem: Item? = nil) {
            self.templateType = templateType
            self.primaryItem = primaryItem
        }

        public init(from reader: inout Parcel.Reader) throws {
            templateType = try reader.readInt32()
            primaryItem = try reader.readPresent(Item.self)
            subtitleItem = try reader.readPresent(Item.self)
            subtitleSupplementalItem = try reader.readPresent(Item.self)
            supplementalLineItem = try reader.readPresent(Item.self)
            supplementalAlarmItem = try reader.readPresent(Item.self)
            layoutWeight = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(templateType)
            for item in [primaryItem, subtitleItem, subtitleSupplementalItem, supplementalLineItem, supplementalAlarmItem] {
                try parcel.appendPresent(item)
            }
            parcel.append(layoutWeight)
        }
    }

    /// The fields that each subclass adds.
    public enum Content: Equatable, Sendable {

        /// `BaseTemplateData`, with none.
        case basic

        /// `CarouselTemplateData`.
        case carousel([CarouselItem], action: TapAction?)

        /// `CombinedCardsTemplateData`. Java reads each card as a
        /// `BaseTemplateData`, so they have no content of their own.
        case combinedCards([Common])

        /// `HeadToHeadTemplateData`: two sides, such as of a match.
        case headToHead(title: Text?, first: Competitor, second: Competitor, action: TapAction?)

        /// `SubCardTemplateData`.
        case subCard(icon: Image?, text: Text?, action: TapAction?)

        /// `SubImageTemplateData`.
        case subImage(texts: [Text], images: [Image], action: TapAction?)

        /// `SubListTemplateData`.
        case subList(icon: Image?, texts: [Text], action: TapAction?)
    }

    /// A side of a ``Content/headToHead(title:first:second:action:)``.
    public struct Competitor: Equatable, Sendable {
        public var icon: Image?
        public var text: Text?

        public init(icon: Image? = nil, text: Text? = nil) {
            self.icon = icon
            self.text = text
        }
    }

    /// `BaseTemplateData.SubItemInfo`.
    public struct Item: BinderParcelable, Equatable, Sendable {

        public var text: Text?
        public var icon: Image?
        public var tapAction: TapAction?
        public var loggingInfo: LoggingInfo?

        public init(text: Text? = nil, icon: Image? = nil, tapAction: TapAction? = nil, loggingInfo: LoggingInfo? = nil) {
            self.text = text
            self.icon = icon
            self.tapAction = tapAction
            self.loggingInfo = loggingInfo
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(
                text: try reader.readPresent(Text.self), icon: try reader.readPresent(Image.self),
                tapAction: try reader.readPresent(TapAction.self), loggingInfo: try reader.readPresent(LoggingInfo.self)
            )
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendPresent(text)
            try parcel.appendPresent(icon)
            try parcel.appendPresent(tapAction)
            try parcel.appendPresent(loggingInfo)
        }
    }

    /// `BaseTemplateData.SubItemLoggingInfo`.
    public struct LoggingInfo: BinderParcelable, Equatable, Sendable {

        public var instanceId: Int32

        /// `SmartspaceTarget.FEATURE_*`.
        public var featureType: Int32

        public var packageName: CharSequence?

        public init(instanceId: Int32, featureType: Int32, packageName: CharSequence? = nil) {
            self.instanceId = instanceId
            self.featureType = featureType
            self.packageName = packageName
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(
                instanceId: try reader.readInt32(), featureType: try reader.readInt32(),
                packageName: try reader.readCharSequence()
            )
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(instanceId)
            parcel.append(featureType)
            try parcel.appendCharSequence(packageName)
        }
    }

    /// `CarouselTemplateData.CarouselItem`.
    public struct CarouselItem: BinderParcelable, Equatable, Sendable {

        public var upperText: Text?
        public var image: Image?
        public var lowerText: Text?
        public var tapAction: TapAction?

        public init(upperText: Text? = nil, image: Image? = nil, lowerText: Text? = nil, tapAction: TapAction? = nil) {
            self.upperText = upperText
            self.image = image
            self.lowerText = lowerText
            self.tapAction = tapAction
        }

        public init(from reader: inout Parcel.Reader) throws {
            self.init(
                upperText: try reader.readPresent(Text.self), image: try reader.readPresent(Image.self),
                lowerText: try reader.readPresent(Text.self), tapAction: try reader.readPresent(TapAction.self)
            )
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendPresent(upperText)
            try parcel.appendPresent(image)
            try parcel.appendPresent(lowerText)
            try parcel.appendPresent(tapAction)
        }
    }

    /// `uitemplatedata.Text`.
    public struct Text: BinderParcelable, Equatable, Sendable {

        public var text: CharSequence?
        public var truncation: Truncation
        public var maxLines: Int32

        /// `TextUtils.TruncateAt`, written as its name.
        public enum Truncation: String, Sendable {
            case start = "START"
            case middle = "MIDDLE"
            case end = "END"
            case marquee = "MARQUEE"
            case endSmall = "END_SMALL"
        }

        public init(_ text: CharSequence, truncation: Truncation = .end, maxLines: Int32 = 1) {
            self.text = text
            self.truncation = truncation
            self.maxLines = maxLines
        }

        public init(from reader: inout Parcel.Reader) throws {
            text = try reader.readCharSequence()
            let name = try reader.readString() ?? "null"
            // Java throws too.
            guard let truncation = Truncation(rawValue: name) else {
                throw ParcelableClassError(expected: "android.text.TextUtils$TruncateAt", actual: name)
            }
            self.truncation = truncation
            maxLines = try reader.readInt32()
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendCharSequence(text)
            parcel.append(truncation.rawValue)
            parcel.append(maxLines)
        }
    }

    /// `uitemplatedata.Icon`: an icon with a description.
    public struct Image: BinderParcelable, Equatable, Sendable {

        public var icon: Icon?
        public var contentDescription: CharSequence?

        /// Recolor it to match the text.
        public var shouldTint: Bool

        public init(_ icon: Icon, contentDescription: CharSequence? = nil, shouldTint: Bool = true) {
            self.icon = icon
            self.contentDescription = contentDescription
            self.shouldTint = shouldTint
        }

        public init(from reader: inout Parcel.Reader) throws {
            icon = try reader.readPresent(Icon.self)
            contentDescription = try reader.readCharSequence()
            shouldTint = try reader.readBool()
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendPresent(icon)
            try parcel.appendCharSequence(contentDescription)
            parcel.append(shouldTint)
        }
    }

    /// `uitemplatedata.TapAction`.
    public struct TapAction: BinderParcelable, Equatable, Sendable {

        public var id: CharSequence?
        public var intent: Intent?
        public var pendingIntent: PendingIntent?
        public var userHandle: UserHandle?
        public var extras: Bundle?

        /// Do it without unlocking.
        public var shouldShowOnLockscreen = false

        public init(id: CharSequence) {
            self.id = id
        }

        public init(from reader: inout Parcel.Reader) throws {
            id = try reader.readCharSequence()
            intent = try reader.readPresent(Intent.self)
            pendingIntent = try reader.readPresent(PendingIntent.self)
            userHandle = try reader.readPresent(UserHandle.self)
            extras = try reader.readBundle()
            shouldShowOnLockscreen = try reader.readBool()
        }

        public func write(to parcel: inout Parcel) throws {
            try parcel.appendCharSequence(id)
            try parcel.appendPresent(intent)
            try parcel.appendPresent(pendingIntent)
            try parcel.appendPresent(userHandle)
            try parcel.appendBundle(extras)
            parcel.append(shouldShowOnLockscreen)
        }
    }
}

// MARK: - Encoding

extension SmartspaceTemplateData {

    private static let package = "android.app.smartspace.uitemplatedata."

    private var className: String {
        switch content {
        case .basic: "BaseTemplateData"
        case .carousel: "CarouselTemplateData"
        case .combinedCards: "CombinedCardsTemplateData"
        case .headToHead: "HeadToHeadTemplateData"
        case .subCard: "SubCardTemplateData"
        case .subImage: "SubImageTemplateData"
        case .subList: "SubListTemplateData"
        }
    }

    /// `writeParcelable`.
    static func write(_ data: Self?, to parcel: inout Parcel) throws {
        guard let data else {
            parcel.appendNullString()
            return
        }
        parcel.append(package + data.className)
        try data.common.write(to: &parcel)
        switch data.content {
        case .basic:
            break
        case let .carousel(items, action):
            try parcel.appendTypedArray(items)
            try parcel.appendPresent(action)
        case let .combinedCards(cards):
            try parcel.appendTypedArray(cards)
        case let .headToHead(title, first, second, action):
            try parcel.appendPresent(title)
            try parcel.appendPresent(first.icon)
            try parcel.appendPresent(second.icon)
            try parcel.appendPresent(first.text)
            try parcel.appendPresent(second.text)
            try parcel.appendPresent(action)
        case let .subCard(icon, text, action):
            try parcel.appendPresent(icon)
            try parcel.appendPresent(text)
            try parcel.appendPresent(action)
        case let .subImage(texts, images, action):
            try parcel.appendTypedArray(texts)
            try parcel.appendTypedArray(images)
            try parcel.appendPresent(action)
        case let .subList(icon, texts, action):
            try parcel.appendPresent(icon)
            try parcel.appendTypedArray(texts)
            try parcel.appendPresent(action)
        }
    }

    /// `readParcelable`. A class this does not know throws, since its fields
    /// cannot be skipped.
    static func readParcelable(from reader: inout Parcel.Reader) throws -> Self? {
        guard let name = try reader.readString() else { return nil }
        guard name.hasPrefix(package) else { throw unknown(name) }
        let className = name.dropFirst(package.count)
        let common = try Common(from: &reader)
        let content: Content
        switch className {
        case "BaseTemplateData":
            content = .basic
        case "CarouselTemplateData":
            content = .carousel(
                try reader.readTypedArray(CarouselItem.self) ?? [], action: try reader.readPresent(TapAction.self)
            )
        case "CombinedCardsTemplateData":
            content = .combinedCards(try reader.readTypedArray(Common.self) ?? [])
        case "HeadToHeadTemplateData":
            let title = try reader.readPresent(Text.self)
            var first = Competitor(icon: try reader.readPresent(Image.self))
            var second = Competitor(icon: try reader.readPresent(Image.self))
            first.text = try reader.readPresent(Text.self)
            second.text = try reader.readPresent(Text.self)
            content = .headToHead(
                title: title, first: first, second: second, action: try reader.readPresent(TapAction.self)
            )
        case "SubCardTemplateData":
            content = .subCard(
                icon: try reader.readPresent(Image.self), text: try reader.readPresent(Text.self),
                action: try reader.readPresent(TapAction.self)
            )
        case "SubImageTemplateData":
            content = .subImage(
                texts: try reader.readTypedArray(Text.self) ?? [], images: try reader.readTypedArray(Image.self) ?? [],
                action: try reader.readPresent(TapAction.self)
            )
        case "SubListTemplateData":
            content = .subList(
                icon: try reader.readPresent(Image.self), texts: try reader.readTypedArray(Text.self) ?? [],
                action: try reader.readPresent(TapAction.self)
            )
        default:
            throw unknown(name)
        }
        return Self(common, content: content)
    }

    private static func unknown(_ name: String) -> ParcelableClassError {
        ParcelableClassError(expected: package + "BaseTemplateData", actual: name)
    }
}
