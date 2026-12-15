import Binder

/// `android.app.SearchableInfo`: how an activity can be searched, from its
/// `searchable` metadata.
///
/// Matches `SearchableInfo.writeToParcel`, unchanged from Android 11 through
/// 16: the fields in the order of the properties, with the ``ComponentName``
/// and, after a count, each ``ActionKey`` in place.
public struct SearchableInfo: BinderParcelable, Hashable, Sendable {

    /// `SearchableInfo.ActionKeyInfo`: a key that acts on the query or a
    /// suggestion. Its key code is an `int32`, followed by three strings.
    public struct ActionKey: BinderParcelable, Hashable, Sendable {

        /// `KeyEvent.KEYCODE_*`.
        public var keyCode: Int32
        public var queryActionMessage: String?
        public var suggestActionMessage: String?

        /// The column of the suggestions that holds the message.
        public var suggestActionMessageColumn: String?

        public init(
            keyCode: Int32, queryActionMessage: String? = nil, suggestActionMessage: String? = nil,
            suggestActionMessageColumn: String? = nil
        ) {
            self.keyCode = keyCode
            self.queryActionMessage = queryActionMessage
            self.suggestActionMessage = suggestActionMessage
            self.suggestActionMessageColumn = suggestActionMessageColumn
        }

        public init(from reader: inout Parcel.Reader) throws {
            keyCode = try reader.readInt32()
            queryActionMessage = try reader.readString()
            suggestActionMessage = try reader.readString()
            suggestActionMessageColumn = try reader.readString()
        }

        public func write(to parcel: inout Parcel) throws {
            parcel.append(keyCode)
            parcel.appendOptionalString(queryActionMessage)
            parcel.appendOptionalString(suggestActionMessage)
            parcel.appendOptionalString(suggestActionMessageColumn)
        }
    }

    public var labelResource: Int32
    public var searchActivity: ComponentName
    public var hintResource: Int32

    /// The `android:searchMode` bits.
    public var searchMode: Int32
    public var iconResource: Int32
    public var searchButtonTextResource: Int32

    /// An `InputType`, by default `TYPE_CLASS_TEXT` (`1`).
    public var searchInputType: Int32

    /// `EditorInfo.IME_*`, by default `IME_ACTION_GO` (`2`).
    public var searchImeOptions: Int32
    public var isIncludedInGlobalSearch: Bool
    public var queriesAfterZeroResults: Bool
    public var detectsURLs: Bool
    public var settingsDescriptionResource: Int32

    /// The content provider that suggests searches.
    public var suggestAuthority: String?
    public var suggestPath: String?
    public var suggestSelection: String?
    public var suggestIntentAction: String?
    public var suggestIntentData: String?

    /// How many characters to wait for before asking for suggestions.
    public var suggestThreshold: Int32

    /// Java writes these from a hash map, in any order.
    public var actionKeys: [ActionKey]
    public var suggestPackage: String?

    /// The `android:voiceSearchMode` bits.
    public var voiceSearchMode: Int32
    public var voiceLanguageModeResource: Int32
    public var voicePromptTextResource: Int32
    public var voiceLanguageResource: Int32
    public var voiceMaxResults: Int32

    public init(
        labelResource: Int32 = 0, searchActivity: ComponentName, hintResource: Int32 = 0, searchMode: Int32 = 0,
        iconResource: Int32 = 0, searchButtonTextResource: Int32 = 0, searchInputType: Int32 = 1,
        searchImeOptions: Int32 = 2, isIncludedInGlobalSearch: Bool = false,
        queriesAfterZeroResults: Bool = false, detectsURLs: Bool = false,
        settingsDescriptionResource: Int32 = 0, suggestAuthority: String? = nil, suggestPath: String? = nil,
        suggestSelection: String? = nil, suggestIntentAction: String? = nil, suggestIntentData: String? = nil,
        suggestThreshold: Int32 = 0, actionKeys: [ActionKey] = [], suggestPackage: String? = nil,
        voiceSearchMode: Int32 = 0, voiceLanguageModeResource: Int32 = 0, voicePromptTextResource: Int32 = 0,
        voiceLanguageResource: Int32 = 0, voiceMaxResults: Int32 = 0
    ) {
        self.labelResource = labelResource
        self.searchActivity = searchActivity
        self.hintResource = hintResource
        self.searchMode = searchMode
        self.iconResource = iconResource
        self.searchButtonTextResource = searchButtonTextResource
        self.searchInputType = searchInputType
        self.searchImeOptions = searchImeOptions
        self.isIncludedInGlobalSearch = isIncludedInGlobalSearch
        self.queriesAfterZeroResults = queriesAfterZeroResults
        self.detectsURLs = detectsURLs
        self.settingsDescriptionResource = settingsDescriptionResource
        self.suggestAuthority = suggestAuthority
        self.suggestPath = suggestPath
        self.suggestSelection = suggestSelection
        self.suggestIntentAction = suggestIntentAction
        self.suggestIntentData = suggestIntentData
        self.suggestThreshold = suggestThreshold
        self.actionKeys = actionKeys
        self.suggestPackage = suggestPackage
        self.voiceSearchMode = voiceSearchMode
        self.voiceLanguageModeResource = voiceLanguageModeResource
        self.voicePromptTextResource = voicePromptTextResource
        self.voiceLanguageResource = voiceLanguageResource
        self.voiceMaxResults = voiceMaxResults
    }

    public init(from reader: inout Parcel.Reader) throws {
        labelResource = try reader.readInt32()
        searchActivity = try ComponentName(from: &reader)
        hintResource = try reader.readInt32()
        searchMode = try reader.readInt32()
        iconResource = try reader.readInt32()
        searchButtonTextResource = try reader.readInt32()
        searchInputType = try reader.readInt32()
        searchImeOptions = try reader.readInt32()
        isIncludedInGlobalSearch = try reader.readInt32() != 0
        queriesAfterZeroResults = try reader.readInt32() != 0
        detectsURLs = try reader.readInt32() != 0
        settingsDescriptionResource = try reader.readInt32()
        suggestAuthority = try reader.readString()
        suggestPath = try reader.readString()
        suggestSelection = try reader.readString()
        suggestIntentAction = try reader.readString()
        suggestIntentData = try reader.readString()
        suggestThreshold = try reader.readInt32()
        actionKeys = try reader.readArray { try ActionKey(from: &$0) } ?? []
        suggestPackage = try reader.readString()
        voiceSearchMode = try reader.readInt32()
        voiceLanguageModeResource = try reader.readInt32()
        voicePromptTextResource = try reader.readInt32()
        voiceLanguageResource = try reader.readInt32()
        voiceMaxResults = try reader.readInt32()
    }

    public func write(to parcel: inout Parcel) throws {
        parcel.append(labelResource)
        try searchActivity.write(to: &parcel)
        parcel.append(hintResource)
        parcel.append(searchMode)
        parcel.append(iconResource)
        parcel.append(searchButtonTextResource)
        parcel.append(searchInputType)
        parcel.append(searchImeOptions)
        parcel.append(Int32(isIncludedInGlobalSearch ? 1 : 0))
        parcel.append(Int32(queriesAfterZeroResults ? 1 : 0))
        parcel.append(Int32(detectsURLs ? 1 : 0))
        parcel.append(settingsDescriptionResource)
        parcel.appendOptionalString(suggestAuthority)
        parcel.appendOptionalString(suggestPath)
        parcel.appendOptionalString(suggestSelection)
        parcel.appendOptionalString(suggestIntentAction)
        parcel.appendOptionalString(suggestIntentData)
        parcel.append(suggestThreshold)
        parcel.append(Int32(actionKeys.count))
        for key in actionKeys { try key.write(to: &parcel) }
        parcel.appendOptionalString(suggestPackage)
        parcel.append(voiceSearchMode)
        parcel.append(voiceLanguageModeResource)
        parcel.append(voicePromptTextResource)
        parcel.append(voiceLanguageResource)
        parcel.append(voiceMaxResults)
    }
}
