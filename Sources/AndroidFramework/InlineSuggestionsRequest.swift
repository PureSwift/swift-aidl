import Binder

/// `android.view.inputmethod.InlineSuggestionsRequest`: a keyboard's offer to
/// show autofill suggestions.
///
/// Matches `InlineSuggestionsRequest.writeToParcel`, the same on Android 11
/// through 16 but for ``tooltipPresentationSpec``, which Android 12 added: a
/// bit for each of the token and that, then the fields in order.
public struct InlineSuggestionsRequest: BinderParcelable, Sendable {

    /// `SUGGESTION_COUNT_UNLIMITED` is the largest `Int32`.
    public var maxSuggestionCount: Int32

    /// How each suggestion can look. The last is for any there are more of.
    public var presentationSpecs: [InlinePresentationSpec]

    /// The app to show the suggestions for.
    public var hostPackageName: String

    public var supportedLocales: LocaleList

    public var extras: Bundle

    /// Set by the system.
    public var hostInputToken: (any IBinder)?

    /// Set by the system.
    public var hostDisplayId: Int32 = -1

    /// Android 12 and later.
    public var tooltipPresentationSpec: InlinePresentationSpec?

    public init(
        maxSuggestionCount: Int32 = .max, presentationSpecs: [InlinePresentationSpec], hostPackageName: String,
        supportedLocales: LocaleList = LocaleList(""), extras: Bundle = Bundle()
    ) {
        self.maxSuggestionCount = maxSuggestionCount
        self.presentationSpecs = presentationSpecs
        self.hostPackageName = hostPackageName
        self.supportedLocales = supportedLocales
        self.extras = extras
    }

    private static let tokenBit: Int32 = 0x20
    private static let tooltipBit: Int32 = 0x80

    public init(from reader: inout Parcel.Reader) throws {
        let bits = try reader.readInt32()
        let maxSuggestionCount = try reader.readInt32()
        let specs = try reader.readParcelableArray(InlinePresentationSpec.self) ?? []
        // Java fails on null for each of these.
        guard let package = try reader.readString(), let locales = try reader.readPresent(LocaleList.self),
            let extras = try reader.readBundle()
        else { throw ParcelError.invalidLength(-1) }
        self.init(
            maxSuggestionCount: maxSuggestionCount, presentationSpecs: specs, hostPackageName: package,
            supportedLocales: locales, extras: extras
        )
        hostInputToken = try reader.readStrongBinder()
        hostDisplayId = try reader.readInt32()
        if AndroidRelease.current >= .android12, bits & Self.tooltipBit != 0 {
            tooltipPresentationSpec = try reader.readPresent(InlinePresentationSpec.self)
        }
    }

    public func write(to parcel: inout Parcel) throws {
        let tooltip = AndroidRelease.current >= .android12 ? tooltipPresentationSpec : nil
        parcel.append((hostInputToken == nil ? 0 : Self.tokenBit) | (tooltip == nil ? 0 : Self.tooltipBit))
        parcel.append(maxSuggestionCount)
        // `writeParcelableList` writes the same as `writeParcelableArray`.
        try parcel.appendParcelableArray(presentationSpecs)
        parcel.append(hostPackageName)
        try parcel.appendPresent(supportedLocales)
        try parcel.appendBundle(extras)
        parcel.appendStrongBinder(hostInputToken)
        parcel.append(hostDisplayId)
        if let tooltip { try parcel.appendPresent(tooltip) }
    }
}

extension InlineSuggestionsRequest: Equatable {

    /// Equal when they hold the same token object and their fields match.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.maxSuggestionCount == rhs.maxSuggestionCount && lhs.presentationSpecs == rhs.presentationSpecs
            && lhs.hostPackageName == rhs.hostPackageName && lhs.supportedLocales == rhs.supportedLocales
            && lhs.extras == rhs.extras && lhs.hostInputToken === rhs.hostInputToken
            && lhs.hostDisplayId == rhs.hostDisplayId && lhs.tooltipPresentationSpec == rhs.tooltipPresentationSpec
    }
}

/// `android.widget.inline.InlinePresentationSpec`: the size and style an
/// inline suggestion can have.
///
/// Matches `InlinePresentationSpec.writeToParcel`, unchanged from Android 11
/// through 16: the least and greatest width and height, and the style.
public struct InlinePresentationSpec: JavaParcelable, Equatable {

    public static var javaClassName: String { "android.widget.inline.InlinePresentationSpec" }

    public var minimumWidth: Int32
    public var minimumHeight: Int32
    public var maximumWidth: Int32
    public var maximumHeight: Int32

    /// What AndroidX's `UiVersions` makes.
    public var style: Bundle

    public init(
        minimumWidth: Int32, minimumHeight: Int32, maximumWidth: Int32, maximumHeight: Int32, style: Bundle = Bundle()
    ) {
        self.minimumWidth = minimumWidth
        self.minimumHeight = minimumHeight
        self.maximumWidth = maximumWidth
        self.maximumHeight = maximumHeight
        self.style = style
    }

    public init(from reader: inout Parcel.Reader) throws {
        self.init(
            minimumWidth: try reader.readInt32(), minimumHeight: try reader.readInt32(),
            maximumWidth: try reader.readInt32(), maximumHeight: try reader.readInt32()
        )
        // Java fails on null.
        guard let style = try reader.readBundle() else { throw ParcelError.invalidLength(-1) }
        self.style = style
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(minimumWidth)
        parcel.append(minimumHeight)
        parcel.append(maximumWidth)
        parcel.append(maximumHeight)
        try parcel.appendBundle(style)
    }
}
